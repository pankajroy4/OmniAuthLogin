class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :omniauthable, omniauth_providers: [:google_oauth2, :github]

  has_many :identities, dependent: :destroy
  attr_accessor :login

  # override Devise's built-in email validation dynamically
  def email_required?
    mobile_number.blank?
  end

  def will_save_change_to_email?
    false if email.blank?
    super
  end

  # ensure either email or mobile is present
  validate :email_or_mobile_present

  validates :mobile_number, uniqueness: true, allow_nil: true, allow_blank: true, format: { with: /\A\d{10}\z/, message: "must be 10 digits" }

  def email_or_mobile_present
    if email.blank? && mobile_number.blank?
      errors.add(:base, "Either email or mobile number must be present")
    end
  end

  def password_required?
    return false if identities.exists? && encrypted_password.blank?
    super
  end

  # def self.from_omniauth(auth)
  #   identity = Identity.find_or_initialize_by(provider: auth.provider, uid: auth.uid)

  #   user = identity.user || User.find_or_initialize_by(email: auth.info.email)

  #   user.name ||= auth.info.name
  #   user.password ||= Devise.friendly_token[0, 20]
  #   user.save! if user.changed?

  #   identity.update!(user: user, token: auth.credentials.token)
  #   user
  # end

  def self.from_omniauth(auth)
    identity = Identity.find_or_initialize_by(provider: auth.provider, uid: auth.uid)
    user = identity.user || User.find_or_initialize_by(email: auth.info.email)

    user.name ||= auth.info.name
    # Only save the user, do NOT set password
    user.save!(validate: false) if user.new_record? || user.changed?

    identity.update!(user: user, token: auth.credentials.token)
    user
  end

  def self.find_for_database_authentication(warden_conditions)
    conditions = warden_conditions.dup
    login = conditions.delete(:login)

    if login.present?
      where(conditions)
        .where("lower(email) = :value OR mobile_number = :value", { value: login.downcase })
        .first
    else
      where(conditions).first
    end
  end
end
