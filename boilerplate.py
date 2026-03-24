import os,pathlib,sys,subprocess,time 

try:
    os.makedirs("topology-{sys.argv[1]}/routers")
    os.makedirs("topology-{sys.argv[1]}/docs")
    os.makedirs("topology-{sys.argv[1]}/switches")
except:
    pass
finally:
    subprocess.run(args=["rm", "-rf", f"topology-{sys.argv[1]}"])
    pass
