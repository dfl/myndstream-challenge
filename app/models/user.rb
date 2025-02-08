class User < ApplicationRecord
  # placeholder for user_id
  has_many :listening_events, class_name: "Ahoy::Event"
end
