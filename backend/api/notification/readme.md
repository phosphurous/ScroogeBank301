How to run using Docker
docker compose --env-file ./config/.env up -d --build


How to run tests
python -m tests.<filename without .py>
e.g. python -m tests.test_config

Note: when running test ensure you are in the notification directory and not the tests directory :)