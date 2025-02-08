class User < ApplicationRecord
  # Associations
  has_many :listening_events, class_name: "Ahoy::Event"

  # Validations
  validates :email, presence: true, uniqueness: true

end
