class CreateOwnershipTables < ActiveRecord::Migration[8.0]
  def change
    create_table :users do |t|
      t.string :name, null: false
      t.string :token_digest
      t.timestamps
    end
    add_index :users, :token_digest, unique: true

    create_table :projects do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      t.timestamps
    end

    create_table :tasks do |t|
      t.references :project, null: false, foreign_key: true, index: false
      t.string :status, null: false, default: "todo"
      t.timestamps
    end
    add_index :tasks, [:project_id, :created_at, :id]
    add_check_constraint :tasks, "status IN ('todo', 'doing', 'done')", name: "tasks_status_allowed"
  end
end
