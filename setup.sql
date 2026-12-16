-- BUSS512 anonymous classroom: run once in Supabase SQL Editor.
create extension if not exists pgcrypto;
create table if not exists public.buss512_sessions (
 code text primary key,
 slide integer not null default -2 check(slide between -2 and 24),
 revealed jsonb not null default '{}'::jsonb,
 passhash text not null,
 revision bigint not null default 0
);
create table if not exists public.buss512_responses (
 code text not null references public.buss512_sessions(code) on delete cascade,
 slide integer not null check(slide between 0 and 24),
 token text not null,
 selected text,
 attempts jsonb not null default '[]'::jsonb,
 primary key(code,slide,token)
);
alter table public.buss512_sessions enable row level security;
alter table public.buss512_responses enable row level security;
revoke all on public.buss512_sessions,public.buss512_responses from anon,authenticated;
create or replace function public.buss512_authorized(c text,p text) returns boolean
language sql security definer set search_path=public as $$
 select exists(select 1 from public.buss512_sessions where code=c and passhash=crypt(p,passhash));
$$;
create or replace function public.buss512_snapshot(c text,p text default null,t text default null)
returns jsonb language plpgsql security definer set search_path=public as $$
declare s record; r record; all_answers jsonb:='{}'; choices jsonb:='{}'; own jsonb:='{}'; total integer;
begin
 select * into s from public.buss512_sessions where code=c;
 if not found then raise exception 'Session not found'; end if;
 if p is not null and public.buss512_authorized(c,p) then
  for r in select * from public.buss512_responses where code=c loop
   all_answers:=jsonb_set(all_answers,array[r.slide::text],coalesce(all_answers->(r.slide::text),'{}'::jsonb)||jsonb_build_object(r.token,r.attempts),true);
   if r.selected is not null then
    choices:=jsonb_set(choices,array[r.slide::text],coalesce(choices->(r.slide::text),'{}'::jsonb)||jsonb_build_object(r.token,r.selected),true);
   end if;
  end loop;
 elsif t is not null then
  for r in select * from public.buss512_responses where code=c and token=t loop
   own:=own||jsonb_build_object(r.slide::text,r.attempts);
  end loop;
 end if;
 select count(distinct token) into total from public.buss512_responses where code=c;
 return jsonb_build_object('slide',s.slide,'revealed',s.revealed,'revision',s.revision,'participants',total,'responses',all_answers,'selections',choices,'mine',own);
end $$;
create or replace function public.buss512_choose(c text,n integer,t text,a text)
returns jsonb language plpgsql security definer set search_path=public as $$
begin
 if n not between 0 and 24 or length(t) not between 8 and 80 or length(a)>1000 then raise exception 'Invalid input'; end if;
 insert into public.buss512_responses(code,slide,token,selected) values(c,n,t,nullif(a,''))
 on conflict(code,slide,token) do update set selected=excluded.selected;
 return jsonb_build_object('ok',true);
end $$;
create or replace function public.buss512_answer(c text,n integer,t text,a text)
returns jsonb language plpgsql security definer set search_path=public as $$
declare arr jsonb; k integer;
begin
 if n not between 0 and 24 or length(t) not between 8 and 80 or length(trim(a))=0 or length(a)>1000 then raise exception 'Invalid input'; end if;
 insert into public.buss512_responses(code,slide,token) values(c,n,t) on conflict do nothing;
 select attempts into arr from public.buss512_responses where code=c and slide=n and token=t for update;
 k:=jsonb_array_length(arr);
 if k>=2 then raise exception 'Two attempts already used';end if;
 update public.buss512_responses set attempts=arr||jsonb_build_array(jsonb_build_object('answer',a)),selected=a where code=c and slide=n and token=t;
 return jsonb_build_object('attempts',k+1);
end $$;
create or replace function public.buss512_present(c text,p text,n integer default null,r text default null,v boolean default null,reset_all boolean default false)
returns jsonb language plpgsql security definer set search_path=public as $$
begin
 if not public.buss512_authorized(c,p) then raise exception 'Incorrect lecturer password';end if;
 if n is not null and n not between -2 and 24 then raise exception 'Invalid slide';end if;
 if r is not null and r !~ '^(?:[0-9]|1[0-9]|2[0-4])$' then raise exception 'Invalid question';end if;
 update public.buss512_sessions set slide=coalesce(n,slide),revealed=case when reset_all then '{}'::jsonb when r is not null then jsonb_set(revealed,array[r],to_jsonb(coalesce(v,false)),true) else revealed end,revision=revision+1 where code=c;
 if reset_all then delete from public.buss512_responses where code=c;end if;
 return jsonb_build_object('ok',true);
end $$;
insert into public.buss512_sessions(code,passhash)
values('4826',crypt('Buss512Buss512',gen_salt('bf')))
on conflict(code) do nothing;
grant execute on function public.buss512_authorized(text,text),public.buss512_snapshot(text,text,text),public.buss512_choose(text,integer,text,text),public.buss512_answer(text,integer,text,text),public.buss512_present(text,text,integer,text,boolean,boolean) to anon,authenticated;
