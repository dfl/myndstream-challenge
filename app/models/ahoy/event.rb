class Ahoy::Event < ApplicationRecord
  include Ahoy::QueryMethods

  self.table_name = "ahoy_events"

  belongs_to :visit
  belongs_to :user, optional: true
  belongs_to :song, optional: true

  after_create_commit do
    broadcast_append_to "events", target: "events", partial: "events/event", locals: { event: self }
  end
end
