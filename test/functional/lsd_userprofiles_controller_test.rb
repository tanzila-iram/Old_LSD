require 'test_helper'

class LsdUserprofilesControllerTest < ActionController::TestCase
  def test_should_get_index
    get :index
    assert_response :success
    assert_not_nil assigns(:lsd_userprofiles)
  end

  def test_should_get_new
    get :new
    assert_response :success
  end

  def test_should_create_lsd_userprofile
    assert_difference('LsdUserprofile.count') do
      post :create, :lsd_userprofile => { }
    end

    assert_redirected_to lsd_userprofile_path(assigns(:lsd_userprofile))
  end

  def test_should_show_lsd_userprofile
    get :show, :id => lsd_userprofiles(:one).id
    assert_response :success
  end

  def test_should_get_edit
    get :edit, :id => lsd_userprofiles(:one).id
    assert_response :success
  end

  def test_should_update_lsd_userprofile
    put :update, :id => lsd_userprofiles(:one).id, :lsd_userprofile => { }
    assert_redirected_to lsd_userprofile_path(assigns(:lsd_userprofile))
  end

  def test_should_destroy_lsd_userprofile
    assert_difference('LsdUserprofile.count', -1) do
      delete :destroy, :id => lsd_userprofiles(:one).id
    end

    assert_redirected_to lsd_userprofiles_path
  end
end
