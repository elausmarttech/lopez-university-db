# Be sure to restart your server when you modify this file.

# Allow the frontend app to call this API from the browser.
# Set CORS_ORIGINS in production (e.g. https://lopez-academy-dev.onrender.com).
# Multiple origins: comma-separated. Default includes Render frontend + localhost for dev.
cors_origins = ENV.fetch(
  "CORS_ORIGINS",
  "https://lopez-academy-dev.onrender.com,http://localhost:4321,http://127.0.0.1:4321,http://localhost:3000,http://127.0.0.1:3000"
).split(",").map(&:strip).reject(&:empty?)
cors_origins = ["*"] if cors_origins.empty?

Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins(*cors_origins)

    resource "*",
      headers: :any,
      expose: ["Authorization"],
      methods: [:get, :post, :put, :patch, :delete, :options, :head]
  end
end
