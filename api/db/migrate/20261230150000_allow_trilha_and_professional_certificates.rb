# frozen_string_literal: true

# Permite que um usuario tenha, para a mesma trilha, tanto o certificado de
# conclusao da trilha (certification_id NULL) quanto o certificado profissional
# de exame (ex: ECWP, certification_id presente). Antes, o indice unico em
# (user_id, learning_path_id) deixava os dois disputarem o mesmo slot, entao
# quem ja tinha o ECWP nunca recebia o certificado de trilha.
class AllowTrilhaAndProfessionalCertificates < ActiveRecord::Migration[8.1]
  def up
    remove_index :certificates, name: "index_certificates_on_user_id_and_learning_path_id"

    add_index :certificates, %i[user_id learning_path_id],
              unique: true,
              where: "certification_id IS NULL",
              name: "idx_certificates_trilha_unique"

    add_index :certificates, %i[user_id certification_id],
              unique: true,
              where: "certification_id IS NOT NULL",
              name: "idx_certificates_professional_unique"
  end

  def down
    remove_index :certificates, name: "idx_certificates_trilha_unique"
    remove_index :certificates, name: "idx_certificates_professional_unique"

    add_index :certificates, %i[user_id learning_path_id],
              unique: true,
              name: "index_certificates_on_user_id_and_learning_path_id"
  end
end
