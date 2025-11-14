# Load testing (Locust)

Quick instructions to run the Locust UI from this directory.

Install
```bash
# install dependencies (if requirements file exists)
pip install -r requirements.txt

# or install locust directly
pip install locust
```

Run Locust (interactive UI)
```bash
# from this load_testing directory
locust
# then open the web UI:
# http://localhost:8089
```

Notes
- Update `locustfile.py` to edit scenarios and target endpoints.
- Stop Locust with Ctrl+C in the terminal.