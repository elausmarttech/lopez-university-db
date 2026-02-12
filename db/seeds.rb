# Create default admin user (idempotent).
# In production, set ADMIN_EMAIL and ADMIN_PASSWORD in the environment.
admin_email = ENV.fetch("ADMIN_EMAIL", "admin@example.com")
admin_password = ENV.fetch("ADMIN_PASSWORD", "password123")

admin = User.find_or_initialize_by(email: admin_email)
admin.password = admin_password
admin.password_confirmation = admin_password
admin.role = :admin
admin.first_name = admin.first_name.presence || ENV.fetch("ADMIN_FIRST_NAME", "Admin")
admin.last_name = admin.last_name.presence || ENV.fetch("ADMIN_LAST_NAME", "User")
admin.save!
puts "Admin user: #{admin.full_name} (#{admin.email}, role: #{admin.role})"
