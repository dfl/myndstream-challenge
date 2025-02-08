Dir[Rails.root.join("vendor/songs/*.mp3")].each do |filepath|
  Song.find_or_create_by!( filepath: )
end

User.find_or_create_by!(email: "admin@myndstream.com")