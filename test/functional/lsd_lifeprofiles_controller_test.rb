require 'test_helper'

class LsdLifeprofilesControllerTest < ActionController::TestCase
  def test_should_get_index
    get :index
    assert_response :success
    assert_not_nil assigns(:lsd_lifeprofiles)
  end

  def test_should_get_new
    get :new
    assert_response :success
  end

  def test_should_create_lsd_lifeprofile
    assert_difference('LsdLifeprofile.count') do
      post :create, :lsd_lifeprofile => { }
    end

    assert_redirected_to lsd_lifeprofile_path(assigns(:lsd_lifeprofile))
  end

  def test_should_show_lsd_lifeprofile
    get :show, :id => lsd_lifeprofiles(:one).id
    assert_response :success
  end

  def test_should_get_edit
    get :edit, :id => lsd_lifeprofiles(:one).id
    assert_response :success
  end

  def test_should_update_lsd_lifeprofile
    put :update, :id => lsd_lifeprofiles(:one).id, :lsd_lifeprofile => { }
    assert_redirected_to lsd_lifeprofile_path(assigns(:lsd_lifeprofile))
  end

  def test_should_destroy_lsd_lifeprofile
    assert_difference('LsdLifeprofile.count', -1) do
      delete :destroy, :id => lsd_lifeprofiles(:one).id
    end

    assert_redirected_to lsd_lifeprofiles_path
  end
end
