# void linux setup

personal setup script & dotfiles maintaining repository for void linux.

### what it does
- installs packages i use
- downloads & maintains my configs
- sets up my graphical environment
- enables & deletes some selected services
- downloads custom packages

### usage

run as a regular user with sudo access:

```sh
chmod +x install.sh
./install.sh
```

there are some overwrites.

this is my personal setup, not meant for general usage.

### encrypt & dencrypt data

encrypt - `bash vault.sh encrypt FILE`

decrypt - `bash vault.sh decrypt FILE.age`
