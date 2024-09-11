require 'digest/sha1'
class LsdUser < ActiveRecord::Base

  EmailAddress = begin
    qtext = '[^\\x0d\\x22\\x5c\\x80-\\xff]'
    dtext = '[^\\x0d\\x5b-\\x5d\\x80-\\xff]'
    atom = '[^\\x00-\\x20\\x22\\x28\\x29\\x2c\\x2e\\x3a-' +
      '\\x3c\\x3e\\x40\\x5b-\\x5d\\x7f-\\xff]+'
    quoted_pair = '\\x5c[\\x00-\\x7f]'
    domain_literal = "\\x5b(?:#{dtext}|#{quoted_pair})*\\x5d"
    quoted_string = "\\x22(?:#{qtext}|#{quoted_pair})*\\x22"
    domain_ref = atom
    sub_domain = "(?:#{domain_ref}|#{domain_literal})"
    word = "(?:#{atom}|#{quoted_string})"
    domain = "#{sub_domain}(?:\\x2e#{sub_domain})*"
    local_part = "#{word}(?:\\x2e#{word})*"
    addr_spec = "#{local_part}\\x40#{domain}"
    pattern = /\A#{addr_spec}\z/
  end
  


  # Virtual attribute for the unencrypted password
  attr_accessor :password

  validates_presence_of     :login
  validates_presence_of     :password #,                   :if => :password_required?
  validates_presence_of     :user_hearaboutus
  validates_format_of       :login, :with => EmailAddress #/^([^@\s]+)@((?:[-a-z0-9]+\.)+[a-z]{2,})$/i
  validates_format_of       :password, :message => "must be alphanumeric", :with => /^(?=.*\d)(?=.*[a-z])(?!.*\s).{4,15}$/
  validates_length_of       :password, :within => 4..15 #, :if => :password_required?
  validates_length_of       :login,    :within => 4..60
  validates_uniqueness_of   :login, :case_sensitive => false
  before_save :encrypt_password
  
  # prevents a user from submitting a crafted form that bypasses activation
  # anything else you want your user to change should be added here.
  attr_accessible :login, :password, :user_hearaboutus, :user_lang, :activationcode       
  
  # Authenticates a user by their login name and unencrypted password.  Returns the user or nil.
  def self.authenticate(login, password)    
     u = find_by_login(login) # need to get the salt and user_password   
     u && u.authenticated?(password) ? u : nil
  end

  # Encrypts some data with the salt.
  def self.encrypt(password, salt)
     Digest::SHA1.hexdigest(salt+password)
  end

  # Encrypts the password with the user salt
  def encrypt(password)
    self.class.encrypt(password, salt)
  end

  def authenticated?(password)
    user_password == encrypt(password)
  end

  def remember_token?
    remember_token_expires_at && Time.now.utc < remember_token_expires_at 
  end

  # These create and unset the fields required for remembering users between browser closes
  def remember_me
    remember_me_for 2.weeks
  end

  def remember_me_for(time)
    remember_me_until time.from_now.utc
  end

  def remember_me_until(time)
    self.remember_token_expires_at = time
    self.remember_token = encrypt("#{login}--#{remember_token_expires_at}")
    save(false)
  end

  def forget_me
    self.remember_token_expires_at = nil
    self.remember_token            = nil
    save(false)
  end
  
  #generate random string with len=10
  def self.rand_password()
    Array.new(5) { rand(256) }.pack('C*').unpack('H*').first
  end

  def self.encrypt_updatepswd(user_hash)
    user_hash["salt"] = Digest::SHA1.hexdigest(Time.now.to_s+user_hash["login"])
    encrypt(user_hash["pswd"],user_hash["salt"])
  end
  
  #update come back
  def self.updateComeback(section, user)
    update_all('user_sectioncomeback = '+ section, 'id='+user.to_s)
  end
  
  def recently_activated?
    @activated
  end
  
  #classes for user activation 
  class ActivationCodeNotFound < StandardError; end
  class AlreadyActivated < StandardError
    attr_reader :user, :message;
    def initialize(user, message=nil)
      @message, @user = message, user
    end
  end
  # Finds the user with the corresponding activation code, activates their account and returns the user.
  # 
  # Raises:
  #  +User::ActivationCodeNotFound+ if there is no user with the corresponding activation code
  #  +User::AlreadyActivated+ if the user with the corresponding activation code has already activated their account
  def self.find_and_activate(activation_code)
    raise ArgumentError if activation_code.nil?
    user = find_by_activationcode(activation_code)
    raise ActivationCodeNotFound if !user
    raise AlreadyActivated.new(user) if user.recently_activated? #state.to_s=="active"
    user.send(:activate)
    user
  end
  
  #activation code methods
   def self.make_activation_code
     Digest::SHA1.hexdigest( Time.now.to_s.split(//).sort_by {rand}.join )
   end        
    
   def self.checkSession(user_id,simonURL)
     if(user_id.nil?)
       simonURL+"lsd_sessions/new"
     else
       0
     end
   end

   #new jucachap
   def self.make_code_iphone
     Digest::SHA1.hexdigest( Time.now.to_s )
   end
   #end jucachap
  
   protected
    # before filter 
    def encrypt_password
      return if self.password.blank?
      self.salt = Digest::SHA1.hexdigest(Time.now.to_s+login) if new_record?
      self.user_password = encrypt(password)
    end
      
    def password_required?
      password.blank? || !password.blank?
    end        

    #activate user update the state and delete de activationcode
    def activate
      @activated = true
      self.activationcode=""
      self.state="active"
      self.user_activationdate="'#{DateTime.now}'"
      self.save(false)
    end
end
