class Ahoy::Event < ApplicationRecord
  broadcasts_refreshes

  include Ahoy::QueryMethods

  self.table_name = "ahoy_events"

  belongs_to :visit
  belongs_to :user, optional: true
  belongs_to :song, optional: true
end
