{ ... }:

{
  imports = [
    ./apparmor
    ./auditd
    ./banners
    ./boot
    ./firewall
    ./kernel
    ./pam
    ./sops
    ./ssh
    ./storage
    ./sudo
    ./sysctl
    ./systemd
    ./usbguard
  ];
}
