This is 

how to run the app:

`bundle install`
`rake db:create db:migrate db:seed`
`bin/dev`

put some mp3s in vendor/songs/
`rake db:seed`

# TODO general
- simplify use of Ahoy gem
  - e.g. use ahoy.event() in the stimulus controller javascript instead of fetch()
    https://github.com/ankane/ahoy?tab=readme-ov-file#events-1
    I didn't do this at first because ahoy_events properties was a text field with serialized json. I modified it to a json field but it's not great for performace as it's not a normalized schema.
  - there is also an ahoy/events/ controller rather than making a special API controller

## TODO for Production Scalability
- use JWT for API authentication, allowing for front-end hosting on different server
- switch Ahoy::DatabaseStore to Kafka
- Use Signed Expiring Links with AWS S3 to access music files
