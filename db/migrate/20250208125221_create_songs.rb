class CreateSongs < ActiveRecord::Migration[8.0]
  def change
    create_table :songs do |t|
      t.string :filename

      adapter = ActiveRecord::Base.connection.adapter_name.downcase.to_sym
      kind = adapter == :postgresql ? :jsonb : :json
      t.send kind, :metadata, null: true

      t.timestamps
    end
  end
end
