# Create default admin user (idempotent).
# Set in environment: ADMIN_EMAIL, ADMIN_PASSWORD, and optionally ADMIN_FIRST_NAME, ADMIN_LAST_NAME.
admin_email = ENV.fetch("ADMIN_EMAIL", "admin@example.com")
admin_password = ENV.fetch("ADMIN_PASSWORD", "password123")
admin_first_name = ENV.fetch("ADMIN_FIRST_NAME", "Admin")
admin_last_name = ENV.fetch("ADMIN_LAST_NAME", "User")

admin = User.find_or_initialize_by(email: admin_email)
admin.password = admin_password
admin.password_confirmation = admin_password
admin.role = :admin
admin.first_name = admin_first_name.presence || admin.first_name.presence || "Admin"
admin.last_name = admin_last_name.presence || admin.last_name.presence || "User"
admin.save!
puts "Admin user: #{admin.full_name} (#{admin.email}, role: #{admin.role})"
