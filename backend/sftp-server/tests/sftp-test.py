import paramiko
import pytest
import os

HOST = "localhost"
PORT = 2222
USERNAME = "demo"
PASSWORD = "password"

def sftp_client():
    transport = paramiko.Transport((HOST, PORT))
    transport.connect(username=USERNAME, password=PASSWORD)
    return paramiko.SFTPClient.from_transport(transport)

def test_can_download_file():
    sftp = sftp_client()
    files = sftp.listdir('.')
    assert "testfile.txt" in files

    sftp.get("testfile.txt", "downloaded_testfile.txt")
    assert os.path.exists("downloaded_testfile.txt")

    with open("downloaded_testfile.txt", "r") as f:
        content = f.read()
        assert "hello" in content

    sftp.close()

def test_cannot_upload_file():
    sftp = sftp_client()
    with open("temp_upload.txt", "w") as f:
        f.write("This should fail")

    with pytest.raises(IOError):
        sftp.put("temp_upload.txt", "temp_upload.txt")

    sftp.close()
