# frozen_string_literal: true

class CertificatePdfGenerator
  DARK_BG = "0D0D0D"
  ACCENT = "10B981"
  TEXT_WHITE = "FFFFFF"
  TEXT_MUTED = "9CA3AF"
  BORDER = "1F2937"

  def initialize(certificate)
    @cert = certificate
    @user = certificate.user
    @path = certificate.learning_path
  end

  def generate_and_upload!
    pdf_data = build_pdf
    url = upload_to_s3(pdf_data)
    @cert.update!(pdf_url: url)
    url
  end

  private

  def build_pdf
    pdf = Prawn::Document.new(page_size: "A4", page_layout: :landscape, margin: 40)

    pdf.fill_color DARK_BG
    pdf.fill_rectangle [pdf.bounds.left - 40, pdf.bounds.top + 40],
                       pdf.bounds.width + 80, pdf.bounds.height + 80

    draw_border(pdf)
    draw_header(pdf)
    draw_body(pdf)
    draw_footer(pdf)

    pdf.render
  end

  def draw_border(pdf)
    pdf.stroke_color ACCENT
    pdf.line_width = 2
    pdf.stroke_rectangle [0, pdf.bounds.top], pdf.bounds.width, pdf.bounds.height

    pdf.line_width = 0.5
    pdf.stroke_color BORDER
    pdf.stroke_rectangle [8, pdf.bounds.top - 8], pdf.bounds.width - 16, pdf.bounds.height - 16
  end

  def draw_header(pdf)
    pdf.fill_color ACCENT
    pdf.text_box "EFFRONT ACADEMY",
                 at: [0, pdf.bounds.top - 40],
                 width: pdf.bounds.width,
                 size: 14,
                 character_spacing: 6,
                 align: :center

    pdf.fill_color TEXT_MUTED
    pdf.text_box "CERTIFICADO DE CONCLUSÃO",
                 at: [0, pdf.bounds.top - 70],
                 width: pdf.bounds.width,
                 size: 10,
                 character_spacing: 4,
                 align: :center

    pdf.stroke_color ACCENT
    pdf.line_width = 1
    y = pdf.bounds.top - 90
    center = pdf.bounds.width / 2.0
    pdf.stroke_line [center - 60, y], [center + 60, y]
  end

  def draw_body(pdf)
    pdf.fill_color TEXT_MUTED
    pdf.text_box "Certificamos que",
                 at: [0, pdf.bounds.top - 120],
                 width: pdf.bounds.width,
                 size: 12,
                 align: :center

    pdf.fill_color TEXT_WHITE
    pdf.text_box @user.name || @user.username,
                 at: [0, pdf.bounds.top - 155],
                 width: pdf.bounds.width,
                 size: 28,
                 style: :bold,
                 align: :center

    pdf.fill_color TEXT_MUTED
    pdf.text_box "concluiu com sucesso a trilha",
                 at: [0, pdf.bounds.top - 200],
                 width: pdf.bounds.width,
                 size: 12,
                 align: :center

    pdf.fill_color ACCENT
    pdf.text_box @path.title,
                 at: [0, pdf.bounds.top - 235],
                 width: pdf.bounds.width,
                 size: 20,
                 style: :bold,
                 align: :center

    pdf.fill_color TEXT_MUTED
    pdf.text_box "na plataforma Effront Academy, demonstrando conhecimento",
                 at: [0, pdf.bounds.top - 270],
                 width: pdf.bounds.width,
                 size: 11,
                 align: :center

    pdf.text_box "em segurança ofensiva e prática em laboratório.",
                 at: [0, pdf.bounds.top - 290],
                 width: pdf.bounds.width,
                 size: 11,
                 align: :center
  end

  def draw_footer(pdf)
    pdf.fill_color BORDER
    y = 70
    center = pdf.bounds.width / 2.0
    pdf.stroke_color BORDER
    pdf.stroke_line [center - 100, y], [center + 100, y]

    pdf.fill_color TEXT_MUTED
    pdf.text_box "Emitido em #{@cert.issued_at.strftime('%d/%m/%Y')}",
                 at: [40, 55],
                 size: 9

    pdf.fill_color ACCENT
    pdf.text_box @cert.code,
                 at: [0, 55],
                 width: pdf.bounds.width - 40,
                 size: 9,
                 align: :right,
                 character_spacing: 1

    pdf.fill_color BORDER
    pdf.text_box "Verifique em academy.effront.gg/certificados/#{@cert.code}",
                 at: [0, 35],
                 width: pdf.bounds.width,
                 size: 8,
                 align: :center
  end

  def upload_to_s3(pdf_data)
    client = Aws::S3::Client.new(
      access_key_id: ENV.fetch("SUPABASE_S3_ACCESS_KEY"),
      secret_access_key: ENV.fetch("SUPABASE_S3_SECRET_KEY"),
      region: ENV.fetch("SUPABASE_S3_REGION", "sa-east-1"),
      endpoint: ENV.fetch("SUPABASE_S3_ENDPOINT"),
      force_path_style: true
    )
    bucket = ENV.fetch("SUPABASE_S3_BUCKET", "academy-avatars")
    key = "certificates/#{@cert.code}.pdf"

    client.put_object(
      bucket: bucket,
      key: key,
      body: pdf_data,
      content_type: "application/pdf"
    )

    base = ENV.fetch("SUPABASE_S3_ENDPOINT").sub(%r{/s3\z}, "")
    "#{base}/object/public/#{bucket}/#{key}"
  end
end
