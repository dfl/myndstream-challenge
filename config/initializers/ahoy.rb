Ahoy.api = true # allow javascript tracking

# set to true for geocoding (and add the geocoder gem to your Gemfile)
# we recommend configuring local geocoding as well
# see https://github.com/ankane/ahoy#geocoding
Ahoy.geocode = false

Ahoy.track_bots = true if Rails.env.test?

module Ahoy
  FK_PROPERTIES = [ :user_id, :song_id ]

  class Store < DatabaseStore
    module PrependForeignKeyProperties
      def slice_data(model, data)
        # pull out foreign key properties into their own columns
        FK_PROPERTIES.each{|key| data[key] ||= data[:properties]&.delete(key) }
        super
      end
    end

    # inject the module
    prepend PrependForeignKeyProperties
  end
end


# TODO - use Kafka for event tracking instead of database

# class Ahoy::Store < Ahoy::BaseStore
#   def track_event(data)
#     publish("ahoy_events", data)
#   end

#   def authenticate(data)
#     publish("ahoy_auth", data)
#   end

#   private

#   def publish(topic, data)
#     Karafka.producer.produce_sync(
#       topic: topic,
#       payload: data.to_json
#     )
#   end
# end
