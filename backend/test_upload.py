import requests, os
url='http://127.0.0.1:5000/upload'
path=os.path.join(os.getcwd(),'uploads','data.csv')
print('Uploading', path)
with open(path,'rb') as f:
    files={'file':('data.csv',f,'text/csv')}
    r=requests.post(url,files=files)
    print('Status', r.status_code)
    try:
        print(r.json())
    except Exception:
        print(r.text)
