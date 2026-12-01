# Submission

Fork URL: https://github.com/Gr33d0/devops-lab-linux-permissions

## Files to commit

- [ ] `fix.sh`: your fix as a script, committed to the repo

## Questions

Answer in your own words. Where a question asks for output, paste it in a code block.

### Q1. List at least six problems you found. For each: the path, what was wrong, and the risk.

**Your answer:**

|Path|What was wrong|Risk| 
|---|---|---|
|/srv/clippy|Owned by intern, so they can edit the top folder even with 755 permissions.|intern could delete or replace files in the app folder.|
| /srv/clippy/config/app.env | Everyone can read and write the app.env | Users could steal confidential credentials|
| /srv/clippy/app/releases | Owned by intern with mode 700; the deploy group has no access.| Deployment can't access the release files.|
|/srv/clippy/app/releases/v1/main.py | Mode 777 (world-writable) and missing SGID. | Anyone can edit it, and new files won't inherit the right group permissions.|
|/srv/clippy/scripts/deploy.sh| Mode 644 means deploy can't execute it.| Developers can't run the deploy script.|
|/srv/clippy/keys/deploy_key|Mode 644 lets other users read the key.|A real private key could be stolen and abused (though this lab key is fake).|
|/srv/clippy/data|Owned by root:root (mode 755), so clippy can't write to it.|The app can't save data, while other users can read it.|
|/srv/clippy/backups/dump|Root-owned binary with the setuid bit (4755).|Could allow privilege escalation if exploited (the lab's copy of true is harmless).|

### Q2. `deploy` got `Permission denied` even though the script's own permissions looked fine. Which tool showed you the real cause, and what was it? Paste the output that proves it.

**Your answer:**

The script is ```namei -l /srv/clippy/app/releases/v1/main.py```

Output:

```
user@DESKTOP:~/devops-lab-linux-permissions$ namei -l /srv/clippy/app/releases/v1/main.py
f: /srv/clippy/app/releases/v1/main.py
drwxr-xr-x root   root   /
drwxr-xr-x root   root   srv
drwxr-xr-x intern intern clippy
drwxr-xr-x intern intern app
drwx------ intern intern releases
                          v1 - Permission denied
```

Since intern is both the owner and the group of /srv/clippy/app/releases (mode 700), deploy falls under others (---). Without execute (x) permission for others, deploy couldn't walk through releases to reach v1/main.py.


### Q3. Explain the SGID bit on a directory in your own words. What happened to a file created in `logs/` before and after you set it?

**Your answer:**

The SGID bit on a directory makes any new file or folder created inside inherit the directory's group instead of the creator's primary group.
Before setting SGID on logs/, a file created there by clippy got clippy as both owner and group. After setting SGID (2775), a new file created in logs/ still had clippy as the owner, but inherited the directory's group (devs) instead.

### Q4. Paste the output of `sudo ./verify.sh` after running your `fix.sh`. It must end with **ALL CHECKS PASSED**.

**Your answer:**

```
== Secrets ==
PASS  intern can NOT read config/app.env
PASS  clippy (the app) CAN read config/app.env
PASS  config/app.env is root:clippy with mode 640
PASS  config/ can be entered by clippy only (750 root:clippy)
== Logs ==
PASS  logs/ is clippy:devs with SGID (2775)
PASS  a file clippy creates in logs/ gets group devs
PASS  deploy (in devs) can read the logs
PASS  intern can NOT write to logs/
== Deployment ==
PASS  deploy can walk into app/releases/ and list v1
PASS  deploy can execute scripts/deploy.sh
PASS  nobody but root can modify scripts/deploy.sh
PASS  clippy can read main.py but NOT modify it
== Keys ==
PASS  keys/deploy_key is deploy:deploy with mode 600
PASS  intern can NOT read the private key
== Data and backups ==
PASS  clippy can write to data/
PASS  intern can NOT read data/
== Whole tree ==
PASS  no world-writable files or directories
PASS  no setuid or setgid files

ALL CHECKS PASSED (18/18)
```

### Q5. Now run `sudo ./panic.sh` and then `sudo ./verify.sh` again. Paste the output, then explain why `chmod -R 777` is never the fix: name two concrete problems `verify.sh` reported.

**Your answer:**

```
== Secrets ==
FAIL  intern can NOT read config/app.env
PASS  clippy (the app) CAN read config/app.env
FAIL  config/app.env is root:clippy with mode 640
FAIL  config/ can be entered by clippy only (750 root:clippy)
== Logs ==
FAIL  logs/ is clippy:devs with SGID (2775)
PASS  a file clippy creates in logs/ gets group devs
PASS  deploy (in devs) can read the logs
FAIL  intern can NOT write to logs/
== Deployment ==
PASS  deploy can walk into app/releases/ and list v1
PASS  deploy can execute scripts/deploy.sh
FAIL  nobody but root can modify scripts/deploy.sh
FAIL  clippy can read main.py but NOT modify it
== Keys ==
FAIL  keys/deploy_key is deploy:deploy with mode 600
FAIL  intern can NOT read the private key
== Data and backups ==
PASS  clippy can write to data/
FAIL  intern can NOT read data/
== Whole tree ==
FAIL  no world-writable files or directories
PASS  no setuid or setgid files

11 CHECK(S) FAILED (7 passed)
```
Running chmod -R 777 gives everyone full read, write, and execute permissions on every file and directory, creating a major security risk where anyone can view sensitive data and read, modify, or execute files they shouldn't.

### Q6. **Tear down.** Paste the output of `sudo ./verify-teardown.sh`. It must end with **TEARDOWN VERIFIED**.

**Your answer:**

PASS  user clippy is gone
PASS  user deploy is gone
PASS  user intern is gone
PASS  group devs is gone
PASS  /srv/clippy is gone

TEARDOWN VERIFIED (5/5)




