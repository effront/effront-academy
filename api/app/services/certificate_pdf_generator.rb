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
  AMBER = "F59E0B"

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

  # Layout espelha o certificado renderizado no web (web/app/pages/certificados/
  # [code].vue): "CERTIFICAMOS QUE" + nome, corpo com a trilha em ambar, linha de
  # meta na ordem CODIGO | DATA | CARGA HORARIA e assinatura a direita.
  def draw_student_info(pdf)
    h = pdf.bounds.height
    w = pdf.bounds.width
    left = w * 0.05
    text_w = w * 0.58
    student = @user.name || @user.username

    pdf.font("DejaVu") do
      pdf.character_spacing(1.2) do
        pdf.text_box "CERTIFICAMOS QUE", at: [left, h * 0.42], width: text_w, size: 8, color: "969696"
      end
    end

    pdf.font("DejaVu", style: :bold) do
      pdf.text_box student, at: [left, h * 0.375], width: text_w, size: 22, color: "FFFFFF"
    end

    pdf.font("DejaVu") do
      pdf.formatted_text_box(
        [
          { text: "concluiu com sucesso a trilha ", color: "A8A8A8" },
          { text: @path.title, color: AMBER, styles: [:bold] },
          { text: ", com um total de #{@path.estimated_hours} horas de conteúdo, na plataforma Effront Academy",
            color: "A8A8A8" }
        ],
        at: [left, h * 0.29], width: text_w, size: 10, leading: 4
      )
    end
  end

  def draw_meta_row(pdf)
    h = pdf.bounds.height
    w = pdf.bounds.width
    y_label = h * 0.17
    y_value = h * 0.13

    col = lambda do |label, value, x, mono: false|
      pdf.font("DejaVu") do
        pdf.character_spacing(0.8) do
          pdf.text_box label, at: [x, y_label], width: 160, size: 5.5, color: "8A8A8A"
        end
      end
      pdf.font(mono ? "DejaVuMono" : "DejaVu") do
        pdf.text_box value, at: [x, y_value], width: 180, size: 9, color: "BEBEBE"
      end
    end

    col.call("CÓDIGO", @cert.code, w * 0.05, mono: true)
    col.call("DATA", format_date(@cert.issued_at), w * 0.34)
    col.call("CARGA HORÁRIA", "#{@path.estimated_hours}h", w * 0.56)
  end

  def draw_validation(pdf)
    h = pdf.bounds.height
    w = pdf.bounds.width
    qr_size = 46
    qr_x = w - qr_size - (w * 0.035)
    qr_y = h * 0.185

    validation_url = "#{VALIDATION_BASE}/#{@cert.code}"
    qr = RQRCode::QRCode.new(validation_url, level: :m)
    png_data = qr.as_png(size: 300, border_modules: 1, color: "ffffff", fill: "111111")

    qr_tempfile = Tempfile.new(["qr", ".png"])
    qr_tempfile.binmode
    qr_tempfile.write(png_data.to_s)
    qr_tempfile.close

    pdf.image qr_tempfile.path, at: [qr_x, qr_y], width: qr_size
    qr_tempfile.unlink

    pdf.font("DejaVu") do
      pdf.text_box "Verifique em\nacademy.effront.gg",
                   at: [qr_x - 12, qr_y - qr_size - 3],
                   width: qr_size + 24,
                   size: 4,
                   align: :center,
                   color: "555555"
    end
  end

  def draw_signature(pdf)
    h = pdf.bounds.height
    w = pdf.bounds.width
    qr_x = w - 46 - (w * 0.035)
    right_edge = qr_x - 18
    y_value = h * 0.13

    sig_w = 108
    pdf.image SIGNATURE_IMG, at: [right_edge - sig_w, h * 0.235], width: sig_w

    box_w = 230
    box_x = right_edge - box_w
    pdf.font("DejaVu", style: :bold) do
      pdf.text_box "Michael D. Bullet", at: [box_x, y_value + 4], width: box_w, size: 7.5, color: "BEBEBE",
                                        align: :right
    end
    pdf.font("DejaVu") do
      pdf.text_box "Fundador - Effront Cybersecurity", at: [box_x, y_value - 7], width: box_w, size: 5, color: "8A8A8A",
                                                       align: :right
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
