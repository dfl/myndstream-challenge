# README

how to run the app:

`bundle install`
`rake db:create db:migrate`
`bin/dev`

put some mp3s in vendor/songs/
`rake db:seed`

# TODO
- simplify use of Ahoy https://github.com/ankane/ahoy?tab=readme-ov-file#events-1
  - use ahoy.event() in the stimulus controller javascript
  - I didn't do this at first because properties is json field and not DB normalized.

## for Production Scalability
- use JWT for API authentication, allowing for front-end hosting on different server
- switch Ahoy::DatabaseStore to Kafka
- Use Signed Expiring Links with AWS S3
