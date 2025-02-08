class Song < ApplicationRecord
  # Associations
  has_one_attached :file
  has_many :listening_events, class_name: "Ahoy::Event"

  # Validations
  validates :file, presence: true
  validate :validate_audio_format

  # Callbacks
  before_validation :attach_uploaded_file, if: -> { filepath.present? }
  before_save :extract_metadata, if: :new_record?
  
  # Attributes
  attr_accessor :filepath # Virtual attribute for file uploads
  def metadata = IndifferentStruct.new(self[:metadata] || {}) # Makes metadata accessible
  delegate_missing_to :metadata

 private

  # Automatically attach and secure file uploads
  def attach_uploaded_file
    return unless filepath.present? && File.exist?(filepath)

    File.open(filepath) do |file|
      # Enforces filename sanitization to prevent path traversal
      sanitized_filename = sanitize_filename(File.basename(filepath))

      self.file.attach(io: file, filename: sanitized_filename, content_type: "audio/mpeg")
    end
  end

  def extract_metadata
    return unless file.attached?

    metadata_source = file_path_on_disk || filepath
    return unless metadata_source && File.exist?(metadata_source)

    tags = WahWah.open(metadata_source)
    self.metadata = %i[
      title artist album albumartist composer comments track track_total
      genre year disc disc_total lyrics duration bitrate sample_rate
      bit_depth file_size images
    ].index_with { |tag_name| tags.send(tag_name) }
  end

  # 🎵 Only allow safe filenames (prevents directory traversal attacks)
  def sanitize_filename(filename)
    filename.gsub(/[^\w\s.-]/, "_")
  end

  # 🎵 Validate that uploaded file is an audio format
  def validate_audio_format
    return unless file.attached?

    if !file.blob.content_type.start_with?("audio")
      errors.add(:file, "must be an audio file (MP3, WAV, etc.)")
    end
  end

  # 🎵 Securely get file path (Absolute path for ActiveStorage disk storage)
  def file_path_on_disk
    if file.attached? && ActiveStorage::Blob.service.is_a?(ActiveStorage::Service::DiskService)
      ActiveStorage::Blob.service.path_for(file.key)
    end
  end
end
