require 'test_helper'

class LsdCurrentsituationsControllerTest < ActionController::TestCase
  def test_should_get_index
    get :index
    assert_response :success
    assert_not_nil assigns(:lsd_currentsituations)
  end

  def test_should_get_new
    get :new
    assert_response :success
  end

  def test_should_create_lsd_currentsituation
    assert_difference('LsdCurrentsituation.count') do
      post :create, :lsd_currentsituation => { }
    end

    assert_redirected_to lsd_currentsituation_path(assigns(:lsd_currentsituation))
  end

  def test_should_show_lsd_currentsituation
    get :show, :id => lsd_currentsituations(:one).id
    assert_response :success
  end

  def test_should_get_edit
    get :edit, :id => lsd_currentsituations(:one).id
    assert_response :success
  end

  def test_should_update_lsd_currentsituation
    put :update, :id => lsd_currentsituations(:one).id, :lsd_currentsituation => { }
    assert_redirected_to lsd_currentsituation_path(assigns(:lsd_currentsituation))
  end

  def test_should_destroy_lsd_currentsituation
    assert_difference('LsdCurrentsituation.count', -1) do
      delete :destroy, :id => lsd_currentsituations(:one).id
    end

    assert_redirected_to lsd_currentsituations_path
  end
end
