# README

how to run the app:

`bundle install`
`rake db:create db:migrate`
`bin/dev`

put some mp3s in vendor/songs/
`rake db:seed`

- prevent scraping of audio file by using DRM authorization

# TODO for Production Scalability
- use JWT for API authentication, allowing for front-end hosting on different server
- switch Ahoy::DatabaseStore to Kafka
- Use Signed Expiring Links with AWS S3
