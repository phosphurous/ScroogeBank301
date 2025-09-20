import paramiko
import pytest
import os

HOST = "sftp-server"
PORT = 22
USERNAME = "demo"
PASSWORD = "password"

def sftp_client():
    transport = paramiko.Transport((HOST, PORT))
    transport.connect(username=USERNAME, password=PASSWORD)
    return paramiko.SFTPClient.from_transport(transport)

def test_can_download_file():
    sftp = None
    try:
        sftp = sftp_client()
        files = sftp.listdir('./upload')
        assert "transactions.csv" in files

        sftp.get("upload/transactions.csv", "downloaded_transactions.csv")
        assert os.path.exists("downloaded_transactions.csv")
    finally:
        if sftp:
            sftp.close()

def test_cannot_upload_file():
    sftp = None
    try:
        sftp = sftp_client()
        with open("temp_upload.csv", "w") as f:
            f.write("This should fail")

        with pytest.raises(IOError):
            sftp.put("temp_upload.csv", "temp_upload.csv")
    finally:
        if sftp:
            sftp.close()
