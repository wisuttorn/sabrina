"""Run: python generate_qr.py https://your-published-site.example/?session=4826\&role=student"""
import sys,qrcode
url=sys.argv[1] if len(sys.argv)>1 else 'http://localhost:3000/?session=4826&role=student'
qrcode.make(url).save('student-qr.png')
print('Generated student-qr.png for',url)
