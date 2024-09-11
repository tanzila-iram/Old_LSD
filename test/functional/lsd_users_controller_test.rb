require File.dirname(__FILE__) + '/../test_helper'
require 'lsd_users_controller'

# Re-raise errors caught by the controller.
class LsdUsersController; def rescue_action(e) raise e end; end

class LsdUsersControllerTest < Test::Unit::TestCase
  # Be sure to include AuthenticatedTestHelper in test/test_helper.rb instead
  # Then, you can remove it from this and the units test.
  include AuthenticatedTestHelper

  fixtures :lsd_users

  def setup
    @controller = LsdUsersController.new
    @request    = ActionController::TestRequest.new
    @response   = ActionController::TestResponse.new
  end

  def test_should_allow_signup
    assert_difference 'LsdUser.count' do
      create_lsd_user
      assert_response :redirect
    end
  end

  def test_should_require_login_on_signup
    assert_no_difference 'LsdUser.count' do
      create_lsd_user(:login => nil)
      assert assigns(:lsd_user).errors.on(:login)
      assert_response :success
    end
  end

  def test_should_require_password_on_signup
    assert_no_difference 'LsdUser.count' do
      create_lsd_user(:password => nil)
      assert assigns(:lsd_user).errors.on(:password)
      assert_response :success
    end
  end

  def test_should_require_password_confirmation_on_signup
    assert_no_difference 'LsdUser.count' do
      create_lsd_user(:password_confirmation => nil)
      assert assigns(:lsd_user).errors.on(:password_confirmation)
      assert_response :success
    end
  end

  def test_should_require_email_on_signup
    assert_no_difference 'LsdUser.count' do
      create_lsd_user(:email => nil)
      assert assigns(:lsd_user).errors.on(:email)
      assert_response :success
    end
  end
  

  

  protected
    def create_lsd_user(options = {})
      post :create, :lsd_user => { :login => 'quire', :email => 'quire@example.com',
        :password => 'quire', :password_confirmation => 'quire' }.merge(options)
    end
end
