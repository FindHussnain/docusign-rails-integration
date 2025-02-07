# Migration to create documents table
class CreateDocuments < ActiveRecord::Migration[7.2]
  def change
    create_table :documents do |t|
      t.string :title
      t.string :docusign_document_id
      t.string :docusign_envelope_id
      t.string :docusign_status
      t.timestamps
    end
  end
end
