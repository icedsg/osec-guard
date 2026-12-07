@echo off
setlocal
if "%OSEC_REPORTER_KEY%"=="" (echo Set OSEC_REPORTER_KEY to the reporter key. 1>&2 & exit /b 2)
if "%OSEC_BAN_FILE%"=="" set "OSEC_BAN_FILE=%ProgramData%\osec-guard\bans.log"
if "%OSEC_REPORT_URL%"=="" set "OSEC_REPORT_URL=https://api.tport.cloud/api/bad-ips/report"
py -3 -c "import datetime,ipaddress,json,os,urllib.request; p=os.environ['OSEC_BAN_FILE']; items=[]; f=open(p,encoding='utf-8') if os.path.exists(p) else []; [items.append((lambda x,d:{'ip':x[1],'first_seen':d,'last_seen':d,'attempts':int(x[3]),'bans':1,'services':[x[2]],'blocked':True})(x,datetime.datetime.fromisoformat(x[0].replace('Z','+00:00')).astimezone(datetime.timezone.utc).isoformat().replace('+00:00','Z'))) for l in f for x in [l.split()] if len(x)==4 and not x[0].startswith('#') and ipaddress.ip_address(x[1]) and int(x[3])>0]; payload={'sensor':'osec-guard','generated_at':datetime.datetime.now(datetime.timezone.utc).isoformat().replace('+00:00','Z'),'window_days':30,'items':items}; req=urllib.request.Request(os.environ['OSEC_REPORT_URL'],data=json.dumps(payload).encode(),headers={'Authorization':'Bearer '+os.environ['OSEC_REPORTER_KEY'],'Content-Type':'application/json'},method='POST'); print(urllib.request.urlopen(req,timeout=30).read().decode()) if items else print('no valid bans to report')"
exit /b %errorlevel%
