# frozen_string_literal: true

# Labs interativos (terminal real no browser) sobem, alem do container alvo, um
# container atacante com ferramentas (nmap, etc) na mesma rede isolada. O template
# diz qual imagem de atacante usar e quanta RAM dar a ela. Nulo = lab sem atacante
# (so alvo), comportamento atual preservado.
class AddAttackerToLabTemplates < ActiveRecord::Migration[8.1]
  def change
    add_column :lab_templates, :attacker_image, :string
    add_column :lab_templates, :attacker_ram, :integer
  end
end
