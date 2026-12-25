#       . : pip install cryptography
#    env var   :
#   CODE_DATA_URL ->  raw  data.enc (  )
#   CODE_KEY      ->  CODE_KEY  secrets.txt
import base64
import json
import os
import sys
import types
import urllib.request

from cryptography.hazmat.primitives.ciphers.aead import AESGCM

DATA_URL = os.environ["CODE_DATA_URL"]
KEY = base64.b64decode(os.environ["CODE_KEY"])

with urllib.request.urlopen(DATA_URL, timeout=30) as r:
    STORE = json.loads(r.read().decode("utf-8"))

AES = AESGCM(KEY)


def decrypt(name):
    item = STORE[name]
    nonce = base64.b64decode(item["nonce"])
    ct = base64.b64decode(item["ct"])
    return AES.decrypt(nonce, ct, None).decode("utf-8")


# poster_tools         `import poster_tools`     
poster_src = decrypt("poster")
mod = types.ModuleType("poster_tools")
mod.__file__ = "<remote:poster_tools>"
exec(compile(poster_src, "poster_tools", "exec"), mod.__dict__)
sys.modules["poster_tools"] = mod

main_src = decrypt("main")
g = {"__name__": "__main__", "__file__": "<remote:bot>"}
exec(compile(main_src, "bot", "exec"), g)
