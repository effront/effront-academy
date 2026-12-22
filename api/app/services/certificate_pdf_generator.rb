# frozen_string_literal: true

class CertificatePdfGenerator
  ASSETS_DIR = Rails.root.join("app/assets/certificates")
  TEMPLATE_DARK = ASSETS_DIR.join("template_dark.png").to_s
  TEMPLATE_LIGHT = ASSETS_DIR.join("template_light.png").to_s
  SIGNATURE_IMG = ASSETS_DIR.join("signature.png").to_s

  VALIDATION_BASE = "https://academy.effront.gg/certificados"
  FONT_REGULAR = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
  FONT_BOLD = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
  FONT_MONO = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf"

  TEMPLATE_W = 1536.0
  TEMPLATE_H = 1024.0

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
    page_w = 842
    page_h = page_w * (TEMPLATE_H / TEMPLATE_W)

    # page_size ja esta em ordem landscape [largura, altura]. NAO usar
    # page_layout: :landscape junto: o Prawn inverte as coords nesse caso e a
    # pagina vira retrato, espremendo o template landscape (cert achatado).
    pdf = Prawn::Document.new(
      page_size: [page_w, page_h],
      margin: 0
    )

    pdf.font_families.update(
      "DejaVu" => { normal: FONT_REGULAR, bold: FONT_BOLD },
      "DejaVuMono" => { normal: FONT_MONO }
    )
    pdf.font "DejaVu"

    draw_background(pdf)
    draw_watermark(pdf)
    draw_student_info(pdf)
    draw_signature(pdf)
    draw_meta_row(pdf)
    draw_validation(pdf)

    pdf.render
  end

  def draw_background(pdf)
    pdf.image TEMPLATE_DARK,
              at: [0, pdf.bounds.top],
              width: pdf.bounds.width,
              height: pdf.bounds.height
  end

  def draw_watermark(pdf)
    h = pdf.bounds.height
    pdf.bounds.width
    name = @user.name || @user.username
    mark = "#{name}  -  #{@cert.code}"

    pdf.save_graphics_state
    pdf.transparent(0.025) do
      pdf.fill_color "FFFFFF"
      pdf.font("DejaVu", style: :bold) do
        y_start = h + 100
        x_start = -200
        rows = 12
        rows.times do |row|
          y = y_start - (row * 55)
          offset = row.odd? ? 150 : 0
          3.times do |col|
            x = x_start + offset + (col * 350)
            pdf.rotate(-25, origin: [x, y]) do
              pdf.text_box mark,
                           at: [x, y],
                           width: 400,
                           size: 9,
                           color: "FFFFFF",
                           overflow: :truncate
            end
          end
        end
      end
    end
    pdf.restore_graphics_state
  end

  def draw_student_info(pdf)
    h = pdf.bounds.height
    w = pdf.bounds.width
    left = w * 0.05
    text_w = w * 0.60

    pdf.fill_color "999999"
    pdf.font("DejaVu") do
      pdf.text_box "Certificamos que",
                   at: [left, h * 0.38],
                   width: text_w,
                   size: 8,
                   color: "999999"
    end

    pdf.fill_color "FFFFFF"
    pdf.font("DejaVu", style: :bold) do
      pdf.text_box @user.name || @user.username,
                   at: [left, h * 0.34],
                   width: text_w,
                   size: 22,
                   color: "FFFFFF"
    end

    pdf.font("DejaVu") do
      body = "concluiu com sucesso a trilha #{@path.title} " \
             "com um total de #{@path.estimated_hours} horas de conteúdo, " \
             "na plataforma Effront Academy"

      pdf.text_box body,
                   at: [left, h * 0.26],
                   width: text_w,
                   size: 10,
                   color: "BBBBBB",
                   leading: 4
    end
  end

  def draw_signature(pdf)
    h = pdf.bounds.height
    w = pdf.bounds.width
    sig_w = 120
    sig_x = w * 0.05
    sig_y = h * 0.15

    pdf.image SIGNATURE_IMG,
              at: [sig_x, sig_y],
              width: sig_w

    pdf.stroke_color "444444"
    pdf.line_width = 0.5
    pdf.stroke_line [sig_x, sig_y - 35], [sig_x + sig_w, sig_y - 35]

    pdf.fill_color "FFFFFF"
    pdf.font("DejaVu", style: :bold) do
      pdf.text_box "Michael D. Bullet",
                   at: [sig_x, sig_y - 39],
                   width: sig_w,
                   size: 7,
                   color: "CCCCCC"
    end

    pdf.font("DejaVu") do
      pdf.text_box "Fundador - Effront Cybersecurity",
                   at: [sig_x, sig_y - 50],
                   width: sig_w,
                   size: 5,
                   color: "888888"
    end
  end

  def draw_meta_row(pdf)
    h = pdf.bounds.height
    w = pdf.bounds.width
    y_label = h * 0.15
    y_value = h * 0.12

    col_date = w * 0.35
    col_hours = w * 0.55
    col_code = w * 0.72

    label_size = 5
    value_size = 8

    %w[Data].each do |_|
      pdf.font("DejaVu") do
        pdf.text_box "DATA", at: [col_date, y_label], width: 100, size: label_size, color: "666666"
        pdf.text_box format_date(@cert.issued_at), at: [col_date, y_value], width: 150, size: value_size,
                                                   color: "CCCCCC"

        pdf.text_box "CARGA HORÁRIA", at: [col_hours, y_label], width: 100, size: label_size, color: "666666"
        pdf.text_box "#{@path.estimated_hours}h", at: [col_hours, y_value], width: 100, size: value_size,
                                                  color: "CCCCCC"
      end

      pdf.font("DejaVuMono") do
        pdf.text_box "CÓDIGO", at: [col_code, y_label], width: 120, size: label_size, color: "666666"
        pdf.text_box @cert.code, at: [col_code, y_value], width: 150, size: value_size, color: "CCCCCC"
      end
    end
  end

  def draw_validation(pdf)
    h = pdf.bounds.height
    w = pdf.bounds.width
    qr_size = 50
    qr_x = w - qr_size - (w * 0.05)
    qr_y = h * 0.17

    validation_url = "#{VALIDATION_BASE}/#{@cert.code}"
    qr = RQRCode::QRCode.new(validation_url, level: :m)
    png_data = qr.as_png(size: 300, border_modules: 1, color: "ffffff", fill: "111111")

    qr_tempfile = Tempfile.new(["qr", ".png"])
    qr_tempfile.binmode
    qr_tempfile.write(png_data.to_s)
    qr_tempfile.close

    pdf.image qr_tempfile.path,
              at: [qr_x, qr_y],
              width: qr_size

    qr_tempfile.unlink

    pdf.font("DejaVu") do
      pdf.text_box "Verifique em\nacademy.effront.gg",
                   at: [qr_x - 10, qr_y - qr_size - 4],
                   width: qr_size + 20,
                   size: 4,
                   align: :center,
                   color: "555555"
    end
  end

  def format_date(date)
    months = %w[janeiro fevereiro março abril maio junho julho agosto setembro outubro novembro dezembro]
    "#{date.day} de #{months[date.month - 1]} de #{date.year}"
  end

  def upload_to_s3(pdf_data)
    client = Aws::S3::Client.new(
      access_key_id: ENV.fetch("SUPABASE_S3_ACCESS_KEY"),
      secret_access_key: ENV.fetch("SUPABASE_S3_SECRET_KEY"),
      region: ENV.fetch("SUPABASE_S3_REGION", "sa-east-1"),
      endpoint: ENV.fetch("SUPABASE_S3_ENDPOINT"),
      force_path_style: true
    )
    # Bucket proprio dos certificados: precisa aceitar application/pdf. O bucket
    # de avatars restringe MIME a imagem e rejeita o PDF (InvalidMimeType).
    bucket = ENV.fetch("SUPABASE_CERTIFICATES_BUCKET", "academy-certificates")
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
