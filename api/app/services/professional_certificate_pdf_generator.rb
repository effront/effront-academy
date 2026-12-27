# frozen_string_literal: true

# Gera o PDF do certificado profissional (ex: ECWP) sobrepondo nome, data,
# credential id e QR de verificacao sobre o template desenhado (template_ecwp.png).
# Espelha o padrao do CertificatePdfGenerator (certificado de trilha), mas o layout
# e o do template da certificacao, que ja traz a badge e a arte.
class ProfessionalCertificatePdfGenerator
  ASSETS_DIR = Rails.root.join("app/assets/certificates")
  TEMPLATE = ASSETS_DIR.join("template_ecwp.png").to_s
  SIGNATURE_IMG = ASSETS_DIR.join("signature.png").to_s
  BADGE_IMG = ASSETS_DIR.join("badge_ecwp.png").to_s

  VALIDATION_BASE = "https://academy.effront.gg/certificados"
  FONT_REGULAR = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
  FONT_BOLD = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
  FONT_MONO = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf"
  # Fonte da marca (titulos), bundlada no repo pra existir no container de prod.
  FONT_NAME = ASSETS_DIR.join("BricolageGrotesque.ttf").to_s

  TEMPLATE_W = 1491.0
  TEMPLATE_H = 1055.0
  INK = "0A0F1E"
  MUTED = "4B5563"

  def initialize(certificate)
    @cert = certificate
    @user = certificate.user
    @certification = certificate.certification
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

    # page_size ja em ordem landscape [largura, altura]; NAO usar page_layout:
    # :landscape junto (o Prawn inverteria as coords e achataria o template).
    pdf = Prawn::Document.new(page_size: [page_w, page_h], margin: 0)

    pdf.font_families.update(
      "DejaVu" => { normal: FONT_REGULAR, bold: FONT_BOLD },
      "DejaVuMono" => { normal: FONT_MONO },
      "Bricolage" => { normal: FONT_NAME, bold: FONT_NAME }
    )
    pdf.font "DejaVu"

    draw_background(pdf)
    draw_badge(pdf)
    draw_name(pdf)
    draw_signature(pdf)
    draw_date(pdf)
    draw_credential_id(pdf)
    draw_qr(pdf)

    pdf.render
  end

  def draw_background(pdf)
    pdf.image TEMPLATE,
              at: [0, pdf.bounds.top],
              width: pdf.bounds.width,
              height: pdf.bounds.height
  end

  # Badge oficial (alta resolucao) no canto inferior direito, a direita do
  # divisor dourado. O template agora vem sem selo, o selo entra aqui.
  def draw_badge(pdf)
    h = pdf.bounds.height
    w = pdf.bounds.width
    badge_w = w * 0.15
    pdf.image BADGE_IMG, at: [w * 0.822, h * 0.285], width: badge_w
  end

  # Nome do profissional: centralizado no espaco em branco entre "This certifies
  # that" e a linha dourada.
  def draw_name(pdf)
    h = pdf.bounds.height
    w = pdf.bounds.width
    name = (@user.name.presence || @user.username).to_s

    pdf.font("Bricolage", style: :bold) do
      pdf.text_box name,
                   at: [w * 0.30, h * 0.825],
                   width: w * 0.62,
                   height: h * 0.10,
                   size: 30,
                   color: INK,
                   align: :center,
                   valign: :center,
                   overflow: :shrink_to_fit
    end
  end

  # Assinatura: imagem apoiada sobre a linha de "Authorized Signature".
  def draw_signature(pdf)
    h = pdf.bounds.height
    w = pdf.bounds.width
    sig_w = w * 0.20
    pdf.image SIGNATURE_IMG, at: [w * 0.29, h * 0.248], width: sig_w
  end

  # Data de emissao: sobre a linha de "Date of Issue".
  def draw_date(pdf)
    h = pdf.bounds.height
    w = pdf.bounds.width
    pdf.font("DejaVu", style: :bold) do
      pdf.text_box format_date(@cert.issued_at),
                   at: [w * 0.535, h * 0.188],
                   width: w * 0.14,
                   size: 11,
                   color: MUTED,
                   align: :center
    end
  end

  # Credential ID: codigo na linha a direita do rotulo "Credential ID".
  def draw_credential_id(pdf)
    h = pdf.bounds.height
    w = pdf.bounds.width
    pdf.font("DejaVuMono") do
      pdf.text_box @cert.code,
                   at: [w * 0.417, h * 0.093],
                   width: w * 0.235,
                   size: 11,
                   color: MUTED,
                   align: :center
    end
  end

  # QR de verificacao dentro do quadro "Verification".
  def draw_qr(pdf)
    h = pdf.bounds.height
    w = pdf.bounds.width
    qr_size = w * 0.068

    validation_url = "#{VALIDATION_BASE}/#{@cert.code}"
    qr = RQRCode::QRCode.new(validation_url, level: :m)
    png_data = qr.as_png(size: 300, border_modules: 0, color: "0A0F1E", fill: "FFFFFF")

    qr_tempfile = Tempfile.new(["qr", ".png"])
    qr_tempfile.binmode
    qr_tempfile.write(png_data.to_s)
    qr_tempfile.close

    pdf.image qr_tempfile.path, at: [w * 0.711, h * 0.197], width: qr_size
    qr_tempfile.unlink
  end

  def format_date(date)
    months = %w[Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec]
    "#{months[date.month - 1]} #{date.day}, #{date.year}"
  end

  def upload_to_s3(pdf_data)
    client = Aws::S3::Client.new(
      access_key_id: ENV.fetch("SUPABASE_S3_ACCESS_KEY"),
      secret_access_key: ENV.fetch("SUPABASE_S3_SECRET_KEY"),
      region: ENV.fetch("SUPABASE_S3_REGION", "sa-east-1"),
      endpoint: ENV.fetch("SUPABASE_S3_ENDPOINT"),
      force_path_style: true
    )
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
