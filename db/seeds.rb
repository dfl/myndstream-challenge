Dir.glob(Rails.root.join("vendor/songs/*.mp3")).each do |filepath|
  Song.import! filepath
end

# # wait a few seconds to allow ActiveStorage to process the file uploads
Song.all.each do |song|
  song.send :extract_metadata
end

User.find_or_create_by!(email: "admin@example.com") do |user|
  user.password = "password"
end
