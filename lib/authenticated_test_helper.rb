module AuthenticatedTestHelper
  # Sets the current lsd_user in the session from the lsd_user fixtures.
  def login_as(lsd_user)
    @request.session[:lsd_user_id] = lsd_user ? lsd_users(lsd_user).id : nil
  end

  def authorize_as(user)
    @request.env["HTTP_AUTHORIZATION"] = user ? ActionController::HttpAuthentication::Basic.encode_credentials(users(user).login, 'test') : nil
  end
end
