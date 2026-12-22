#!/bin/bash
# Apache troubleshooting script. Run with sudo.

conf=/etc/httpd/conf/httpd.conf

echo "--- Port and DocumentRoot ---"
port=$(grep "^Listen" $conf | head -n 1 | awk '{print $2}')
docroot=$(grep "^DocumentRoot" $conf | awk '{print $2}' | tr -d '"')
echo "Port: $port"
echo "DocumentRoot: $docroot"

echo "--- SELinux Mode ---"
if [ "$(getenforce)" = "Enforcing" ]
then
    echo "MAC security is active"
else
    echo "Improving security, setting enforcing mode"
    if setenforce 1
    then
        echo "MAC security activated"
    else
        echo "Could not enable SELinux"
    fi
fi

echo "--- DocumentRoot ---"
if [ -d "$docroot" ]
then
    echo "DocumentRoot exists"
    if ls -Zd $docroot | grep -q httpd_sys_content_t
    then
        echo "SELinux context is correct"
    else
        echo "Error in SELinux context of DocumentRoot"
        semanage fcontext -a -t httpd_sys_content_t "$docroot(/.*)?"
        restorecon -R $docroot && echo "SELinux context issue resolved"
    fi
else
    echo "DocumentRoot does not exist"
fi

echo "--- SELinux Port ---"
if semanage port -l | grep "^http_port_t" | grep -qw $port
then
    echo "Port is allowed in SELinux"
else
    echo "Error: port $port missing in SELinux"
    semanage port -a -t http_port_t -p tcp $port || semanage port -m -t http_port_t -p tcp $port
    echo "SELinux port command completed"
fi

echo "--- Firewall ---"
firewall-cmd --list-services
firewall-cmd --list-ports
if firewall-cmd --query-port=$port/tcp || { [ "$port" = "80" ] && firewall-cmd --query-service=http; }
then
    echo "Port is allowed in firewall"
else
    firewall-cmd --permanent --add-port=$port/tcp
    firewall-cmd --reload
    echo "Port added in firewall"
fi

echo "--- Apache Service ---"
if systemctl is-active --quiet httpd
then
    echo "Apache is running"
else
    echo "Apache is not running, starting it"
    httpd -t
    systemctl start httpd || journalctl -u httpd -n 10
fi

echo "--- Curl Test ---"
code=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:$port)
echo "HTTP code: $code"
