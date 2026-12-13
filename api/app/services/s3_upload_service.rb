# frozen_string_literal: true

class S3UploadService
  ALLOWED_IMAGE_TYPES = %w[image/jpeg image/png image/gif image/webp].freeze
  CONVERTIBLE_TYPES = %w[image/jpeg image/png image/gif].freeze
  MAX_SIZE_MB = 5
  MAX_SIZE_BYTES = MAX_SIZE_MB * 1024 * 1024

  def initialize
    @client = Aws::S3::Client.new(
      access_key_id: ENV.fetch("SUPABASE_S3_ACCESS_KEY"),
      secret_access_key: ENV.fetch("SUPABASE_S3_SECRET_KEY"),
      region: ENV.fetch("SUPABASE_S3_REGION", "sa-east-1"),
      endpoint: ENV.fetch("SUPABASE_S3_ENDPOINT"),
      force_path_style: true
    )
    @bucket = ENV.fetch("SUPABASE_S3_BUCKET", "academy-avatars")
  end

  def upload(file, prefix: "avatars")
    validate!(file)

    body, content_type, ext = convert_to_webp(file)
    key = "#{prefix}/#{SecureRandom.uuid}#{ext}"

    @client.put_object(
      bucket: @bucket,
      key: key,
      body: body,
      content_type: content_type
    )

    { key: key, url: public_url(key), content_type: content_type, size: body.bytesize }
  end

  def public_url(key)
    base = ENV.fetch("SUPABASE_S3_ENDPOINT").sub(%r{/s3\z}, "")
    "#{base}/object/public/#{@bucket}/#{key}"
  end

  private

  def convert_to_webp(file)
    raw = file.read
    file.rewind

    unless CONVERTIBLE_TYPES.include?(file.content_type)
      return [raw, file.content_type, File.extname(file.original_filename).downcase]
    end

    require "vips"
    image = Vips::Image.new_from_buffer(raw, "")
    webp_buf = image.write_to_buffer(".webp", Q: 95, strip: true)
    [webp_buf, "image/webp", ".webp"]
  end

  def validate!(file)
    unless ALLOWED_IMAGE_TYPES.include?(file.content_type)
      raise ArgumentError, "Tipo de arquivo não permitido. Permitidos: #{ALLOWED_IMAGE_TYPES.join(', ')}"
    end

    return unless file.size > MAX_SIZE_BYTES

    raise ArgumentError, "Arquivo muito grande. Máximo: #{MAX_SIZE_MB}MB"
  end
end
