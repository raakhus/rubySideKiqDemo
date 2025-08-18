# README

a quick app to demonstrate a ruby rails program with sidekiq and redis

build the image run the container
- docker-compose up build

close it down
-ctrl c
or
-docker-compose down

run the curl commands against the available endpoints and see your DB updated!

## Demo: queue → work → done (Rails + Sidekiq)

> Make sure the stack is running: `docker compose up` (and you see Puma listening).

```bash
# get all items (should be `[]` on a fresh DB)
curl -s http://127.0.0.1:3000/items

# create a pending and queued item

curl -s -X POST http://127.0.0.1:3000/items \
  -H "Content-Type: application/json" \
  -d '{"name":"first","status":"pending"}'

# already queued → worker should pick it up automatically
curl -s -X POST http://127.0.0.1:3000/items \
  -H "Content-Type: application/json" \
  -d '{"name":"second","status":"queued"}'

# verify your made items (or see the 200)
curl -s http://127.0.0.1:3000/items

# instpect sidekiq UI HTML
Open http://127.0.0.1:3000/sidekiq

# tail worker logs
docker compose logs -f worker

# fan out job (get all pending jobs)
curl -s -X POST "http://127.0.0.1:3000/items/fanout?batch=100"

# check status - queued items (should show the ones being worked)
curl -s "http://127.0.0.1:3000/items?status=queued"

# after ~12s (job sleeps 10), they should be done
curl -s "http://127.0.0.1:3000/items?status=done"

