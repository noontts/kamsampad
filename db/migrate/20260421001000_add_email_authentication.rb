class AddEmailAuthentication < ActiveRecord::Migration[8.1]
  def change
    remove_index :users, [ :provider, :uid ]
    remove_index :users, :email

    rename_column :users, :email, :email_address
    add_column :users, :password_digest, :string

    change_column_null :users, :provider, true
    change_column_null :users, :uid, true

    add_index :users, :email_address, unique: true
    add_index :users, [ :provider, :uid ], unique: true, where: "provider IS NOT NULL AND uid IS NOT NULL"

    create_table :sessions do |t|
      t.references :user, null: false, foreign_key: true
      t.string :ip_address
      t.string :user_agent

      t.timestamps
    end
  end
end
