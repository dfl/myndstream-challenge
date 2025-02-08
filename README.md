# README

how to run the app:

`bundle install`
`rake db:create db:migrate`
`bin/dev`

put some mp3s in vendor/songs/
`rake db:seed`


# TODO
- prevent scraping of audio file by using DRM authorization
- switch Ahoy::DatabaseStore to Kafka for better production scaling
