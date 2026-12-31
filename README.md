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

encrypt - `openssl enc -aes-256-cbc -pbkdf2 -md sha512 -iter 1000000 -saltlen 16 -in MYFILE | tee MYFILE.enc | sha512sum | sed 's/-$/MYFILE.enc/' > MYFILE.enc.sha512`

decrypt - `sha512sum -c MYFILE.enc.sha512 && openssl enc -d -aes-256-cbc -pbkdf2 -md sha512 -iter 1000000 -saltlen 16 -in MYFILE.enc -out MYFILE`
