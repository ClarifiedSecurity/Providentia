# frozen_string_literal: true

if Rails.env.development?
  OpenIDConnect.http_config do |faraday|
    faraday.ssl.verify = false
  end
end
