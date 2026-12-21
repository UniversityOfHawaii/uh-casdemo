##### Running on the AWS VM

The app runs on `aws-cdm99.its.hawaii.edu` as the `casdemod` account, in the
Tomcat 11 unpacked in `~/tomcat`. It is managed the same way as on the on-prem
servers, with `app`, `prep`, and `deploy` in `casdemod`'s home, and its
settings in `~/app.parameters`.

The files...

- `app` — `start`, `stop`, `restart`, or `status` Tomcat, through systemd.
- `prep` — copies `~/casdemo.war` into `~/tomcat/webapps`, keeping the previous one.
- `deploy` — removes the old unpacked app, so Tomcat unpacks the new war. Run while stopped.
- `rotate-logs` — moves the logs into a dated folder at each start; removes folders older than 30 days.
- `setenv.sh` — Tomcat reads it at startup; it reads `~/app.parameters`.
- `tomcat.service` — the systemd service that runs Tomcat for `casdemod`.
- `app.parameters` — the settings: `CTX_NAME`, memory, and the Spring profile.

##### Deploying

Build the war...

    $ ./gradlew clean war

Copy it to the VM...

    $ scp build/libs/casdemo.war aws-cdm99.its.hawaii.edu:

On the VM, pass it to `casdemod` through `/tmp`...

    $ cp casdemo.war /tmp/
    $ su - casdemod
    $ cp /tmp/casdemo.war ~/

Deploy it, the same steps the on-prem Jenkins job runs...

    $ ./prep; ./app stop; sleep 30; ./deploy; ./app start

Check it...

    $ ./app status
    $ curl -s localhost:8080/casdemo/actuator/health

The logs are in `~/tomcat/logs`.

##### One-time setup

Needed once on a new VM.

An SA turns on linger, so `casdemod`'s Tomcat starts at boot...

    $ sudo loginctl enable-linger casdemod

In `~/tomcat/conf/server.xml`, on the `<Host>` line, set `autoDeploy="false"`,
so Tomcat doesn't redeploy the war when `prep` copies it in while Tomcat is running.

Copy the files to the VM...

    $ scp aws/app.parameters aws/app aws/prep aws/deploy aws/rotate-logs aws/setenv.sh aws/tomcat.service aws-cdm99.its.hawaii.edu:

On the VM, pass them to `casdemod` through `/tmp`...

    $ cp app.parameters app prep deploy rotate-logs setenv.sh tomcat.service /tmp/
    $ su - casdemod

As `casdemod`, put them in place...

    $ cp /tmp/app.parameters /tmp/app /tmp/prep /tmp/deploy /tmp/rotate-logs ~/
    $ chmod +x ~/app ~/prep ~/deploy ~/rotate-logs
    $ cp /tmp/setenv.sh ~/tomcat/bin/
    $ mkdir -p ~/.config/systemd/user
    $ cp /tmp/tomcat.service ~/.config/systemd/user/

Turn on the service. The `export` is needed because `su` doesn't set it...

    $ export XDG_RUNTIME_DIR=/run/user/$(id -u)
    $ systemctl --user daemon-reload
    $ systemctl --user enable tomcat

After changing `tomcat.service`, copy it into place again and rerun `daemon-reload`.
