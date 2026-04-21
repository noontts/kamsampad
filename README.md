# Kamsampad

Ruby on Rails app using PostgreSQL from Docker Compose.

## Requirements

- Ruby 3.4.9
- Docker Desktop

## Setup

Use the Homebrew Ruby in this shell:

```sh
export PATH="/opt/homebrew/opt/ruby@3.4/bin:/opt/homebrew/lib/ruby/gems/3.4.0/bin:$PATH"
```

Start PostgreSQL:

```sh
docker compose up -d postgres
```

Install dependencies:

```sh
bundle install
```

Create and migrate databases:

```sh
bin/rails db:create db:migrate
```

Run the app:

```sh
bin/rails server
```

The app will be available at http://127.0.0.1:3000.
