# SFTP Server Setup with Docker

## 1. Generate SSH keys
```
ssh-keygen -t rsa -b 4096 -f ~/.ssh/crm_sftp_key
```
This will create:

Private key: ```~/.ssh/crm_sftp_key```

Public key: ```~/.ssh/crm_sftp_key.pub```
## 2. Copy the public key to ./keys/authorized_keys

## 3. Start the SFTP server
```
docker-compose up -d
```
The server will listen on port 2222.

## 4. Connect to the SFTP server (client side)
```
sftp -i path\to\.ssh\crm_sftp_key -P 2222 demo@localhost
```
Use ```localhost``` if the server is local, or an IP/hostname if remote.
Use the username: ```demo```
When prompted, enter the password: ```password```

## 5. Download files from SFTP session
```
ls                # list files
cd upload         # go to upload folder if needed
get transactions.csv      # download a file
exit           
```

## Troubleshooting
If you get a "WARNING: REMOTE HOST IDENTIFICATION HAS CHANGED!" warning, remove the old key from your known_hosts:
```
ssh-keygen -R "[localhost]:2222"
```