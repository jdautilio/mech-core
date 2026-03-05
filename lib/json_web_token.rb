module JsonWebToken
  SECRET = Rails.application.secret_key_base
  ALGORITHM = "HS256"
  DEFAULT_EXPIRY = 24.hours

  def self.encode(payload, exp: DEFAULT_EXPIRY.from_now)
    payload = payload.merge(exp: exp.to_i)
    JWT.encode(payload, SECRET, ALGORITHM)
  end

  def self.decode(token)
    body, = JWT.decode(token, SECRET, true, algorithms: [ALGORITHM])
    HashWithIndifferentAccess.new(body)
  rescue JWT::DecodeError => e
    raise e
  end
end
