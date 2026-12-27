# void linux setup

personal setup script & dotfiles maintaining repository for void linux.

meant to be used on a fresh installation, with my own preferences, packages, dotfiles and system configuration.

### what it does
- installs packages i use
- downloads & maintains my configs and dotfiles
- sets up my graphical environment
- enables & deletes some selected services
- downloads custom packages

### usage

run as a regular user with sudo access:

```sh
chmod +x install.sh
./install.sh
```

there are some overwrites and assumptions.

this is my personal setup, not meant for general usage.

### encrypt & dencrypt data

encrypt - `gpg --symmetric --no-symkey-cache --cipher-algo AES256 --s2k-mode 3 --s2k-digest-algo SHA512 --s2k-count 65011712 MYFILE`

dencrypt - `gpg --no-symkey-cache --output MYFILE --decrypt MYFILE.gpg`
