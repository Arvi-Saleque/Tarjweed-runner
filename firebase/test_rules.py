#!/usr/bin/env python3
"""Checks firebase/database.rules.json against the local Database Emulator.

Nothing here touches the live Firebase project. Run from the repo folder:
    firebase emulators:start --only database --project demo-tr
    python3 firebase/test_rules.py        (in a second terminal)
Every line should say PASS (it waits 11 s once, for the 10-second rule).
"""
import base64
import json
import sys
import time
import urllib.request
B="http://127.0.0.1:9000"; NS="?ns=demo-tr-default-rtdb"
def tok(uid):
    e=lambda d: base64.urlsafe_b64encode(json.dumps(d).encode()).decode().rstrip("=")
    now=int(time.time())
    return e({"alg":"none","typ":"JWT"})+"."+e({"uid":uid,"user_id":uid,"sub":uid,"iat":now,"exp":now+3600,"aud":"demo-tr","iss":"https://securetoken.google.com/demo-tr","firebase":{"sign_in_provider":"anonymous"}})+"."
def req(method,path,body=None,uid=None,extra=""):
    url=B+path+".json"+NS+extra+(("&auth="+tok(uid)) if uid else "")
    data=None if body is None else json.dumps(body).encode()
    r=urllib.request.Request(url,data=data,method=method,headers={"Content-Type":"application/json"})
    try:
        with urllib.request.urlopen(r) as resp: return resp.status
    except urllib.error.HTTPError as e: return e.code
good={"name":"আয়েশা","distance":120,"coins":5,"mode":"listen","difficulty":"easy","runner_id":"bd_salwar","timestamp":{".sv":"timestamp"}}
def w(**k): d=dict(good); d.update(k); return d
cases=[
 ("no sign-in write denied", req("PUT","/leaderboard/alice",good), 401),
 ("old-style POST push denied", req("POST","/leaderboard",good,uid="alice"), 401),
 ("own entry allowed", req("PUT","/leaderboard/alice",good,uid="alice"), 200),
 ("other's entry denied", req("PUT","/leaderboard/alice",w(distance=999),uid="bob"), 401),
 ("too soon (10 s) denied", req("PUT","/leaderboard/alice",w(distance=300),uid="alice"), 401),
 ("bob own ok", req("PUT","/leaderboard/bob",good,uid="bob"), 200),
 ("huge distance denied", req("PUT","/leaderboard/carol",w(distance=999999),uid="carol"), 401),
 ("negative coins denied", req("PUT","/leaderboard/carol",w(coins=-1),uid="carol"), 401),
 ("fraction denied", req("PUT","/leaderboard/carol",w(distance=1.5),uid="carol"), 401),
 ("long name denied", req("PUT","/leaderboard/carol",w(name="x"*40),uid="carol"), 401),
 ("extra field denied", req("PUT","/leaderboard/carol",w(email="a@b.c"),uid="carol"), 401),
 ("client time denied", req("PUT","/leaderboard/carol",w(timestamp=123),uid="carol"), 401),
 ("bad mode denied", req("PUT","/leaderboard/carol",w(mode="<script>"),uid="carol"), 401),
 ("missing field denied", req("PUT","/leaderboard/carol",{k:v for k,v in good.items() if k!="coins"},uid="carol"), 401),
 ("write elsewhere denied", req("PUT","/other",{"a":1},uid="carol"), 401),
 ("public leaderboard read ok", req("GET","/leaderboard"), 200),
 ("top-100 query ok", req("GET","/leaderboard",extra='&orderBy=%22distance%22&limitToLast=100'), 200),
 ("root read denied", req("GET","/"), 401),
]
fails=0
for n,got,exp in cases:
    ok=got==exp; fails+= not ok
    print(("PASS" if ok else "FAIL"),n,got)
print("waiting 11 s for the lower-score and higher-score checks"); time.sleep(11)
for n,got,exp in [("lower score denied", req("PUT","/leaderboard/alice",w(distance=50),uid="alice"),401),("higher score allowed", req("PUT","/leaderboard/alice",w(distance=500),uid="alice"),200)]:
    ok=got==exp; fails+= not ok; print(("PASS" if ok else "FAIL"),n,got)
sys.exit(fails)
