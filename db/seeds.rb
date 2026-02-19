# Course header images (Google Drive) – idempotent
COURSE_HEADER_IMAGE_IDS = %w[
  1OGThaYgbI4VgWbqft3tVl1Ij619NIW2G
  15B3MWi2q4iaET7x2h8-Ffh61SKqAO4Qj
  1RJHUXFZZM2c6tWGjnKm5qKDn6dfB4O2E
  1M2k4f9pcmgQKOlOmePKWg6RhkOiG8Iv6
  1pOKQYitXC3q-ewGLm01_NkUYFnz5SJze
  1Ec3ICNrw0BLRqAueoetWlrl3NpG2uDIX
  1oEHgRSRUE7rbiz1ihKj3FbW1F_Sq_cyt
  1VtSceBUsKMqSd5vZSf01zZOYnsSKjrjN
  1akuED0wzqnIWu3iI34yr41Q9J3WYuWuy
  1cGAH0j1hHEBV9dV3VWOo1zy3mVHzqxkK
  1mLhVrO9LezSye4yUpw_QoJh_ekJg-gUM
  1VYl1J8KOZiCmY_068MiwqGXh25tWVpKk
].freeze

COURSE_HEADER_IMAGE_IDS.each_with_index do |file_id, i|
  CourseHeaderImage.find_or_create_by!(google_drive_file_id: file_id) do |img|
    img.label = "Header #{i + 1}"
  end
end
puts "Course header images: #{CourseHeaderImage.count}"

# Create default admin user (idempotent).
# Set in environment: ADMIN_EMAIL, ADMIN_PASSWORD, and optionally ADMIN_FIRST_NAME, ADMIN_LAST_NAME.
# If the admin already exists, we do NOT overwrite password or role (safe for production re-seeds).
admin_email = ENV.fetch("ADMIN_EMAIL", "admin@example.com")
admin_password = ENV.fetch("ADMIN_PASSWORD", "password123")
admin_first_name = ENV.fetch("ADMIN_FIRST_NAME", "Admin")
admin_last_name = ENV.fetch("ADMIN_LAST_NAME", "User")

admin = User.find_or_initialize_by(email: admin_email)
if admin.new_record?
  admin.password = admin_password
  admin.password_confirmation = admin_password
  admin.role = :admin
  admin.first_name = admin_first_name.presence || "Admin"
  admin.last_name = admin_last_name.presence || "User"
  admin.save!
  puts "Admin user created: #{admin.full_name} (#{admin.email}, role: #{admin.role})"
else
  puts "Admin user already exists: #{admin.full_name} (#{admin.email}) – skipped (no changes)"
end
