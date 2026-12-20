#!/bin/sh
# TODO: fix all these to support weird usernames and ipv6
< /var/log/authlog \
  grep 'sshd.*Invalid user'|sed -es'%^.* from%%g' -es'% port.*$%%g' |\
  xargs doas pfctl -t scannerbots -T add
doas zcat /var/log/authlog.* | \
  grep 'sshd.*Invalid user'|sed -es'%^.* from%%g' -es'% port.*$%%g' |\
  xargs doas pfctl -t scannerbots -T add
< /var/log/authlog \
  awk '/Disconnected from invalid user/ {print $11}'| \
  sort -n|uniq|grep -v '[[:alpha:]]'|xargs doas pfctl -t scannerbots -T add
doas zcat /var/log/authlog.* | \
  awk '/Disconnected from invalid user/ {print $11}'| \
  sort -n|uniq|grep -v '[[:alpha:]]'|xargs doas pfctl -t scannerbots -T add
< /var/log/authlog \
  awk '/Disconnected from authenticating user/ {print $11}'| \
  sort -n|uniq|grep -v '[[:alpha:]]'|xargs doas pfctl -t scannerbots -T add
doas zcat /var/log/authlog.* | \
  awk '/Disconnected from authenticating user/ {print $11}'| \
  sort -n|uniq|grep -v '[[:alpha:]]'|xargs doas pfctl -t scannerbots -T add
< /var/log/authlog \
  awk '/Unable to negotiate/ {print $10}'| \
  sort -n|uniq|grep -v '[[:alpha:]]'|xargs doas pfctl -t scannerbots -T add
doas zcat /var/log/authlog.* | \
  awk '/Unable to negotiate/ {print $10}'| \
  sort -n|uniq|grep -v '[[:alpha:]]'|xargs doas pfctl -t scannerbots -T add
# Optional $1: path to the blessed nodes file (default ../pf.blessed_nodes,
# relative to the current directory). Load it into <blessed_nodes>, then
# drop every scannerbots entry that falls inside a blessed address or
# subnet. A plain "-T delete -f" only removes exact matches, so a blessed
# 192.168.2.0/24 would never remove a scanned-in 192.168.2.242.
BLESSED="${1:-../pf.blessed_nodes}"
if [ -r "$BLESSED" ]; then
  doas pfctl -q -t blessed_nodes -T replace -f "$BLESSED"
  doas pfctl -t scannerbots -T show | \
    doas pfctl -t blessed_nodes -T test -v -f - 2>/dev/null | \
    awk '$1 == "M" {print $2}' | \
    doas pfctl -q -t scannerbots -T delete -f -
fi
T=$(mktemp) && doas pfctl -t scannerbots -T show > "$T" && \
  doas mv "$T" /etc/pf.scannerbots
