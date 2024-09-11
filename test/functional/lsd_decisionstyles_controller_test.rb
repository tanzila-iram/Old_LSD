require 'test_helper'

class LsdDecisionstylesControllerTest < ActionController::TestCase
  def test_should_get_index
    get :index
    assert_response :success
    assert_not_nil assigns(:lsd_decisionstyles)
  end

  def test_should_get_new
    get :new
    assert_response :success
  end

  def test_should_create_lsd_decisionstyle
    assert_difference('LsdDecisionstyle.count') do
      post :create, :lsd_decisionstyle => { }
    end

    assert_redirected_to lsd_decisionstyle_path(assigns(:lsd_decisionstyle))
  end

  def test_should_show_lsd_decisionstyle
    get :show, :id => lsd_decisionstyles(:one).id
    assert_response :success
  end

  def test_should_get_edit
    get :edit, :id => lsd_decisionstyles(:one).id
    assert_response :success
  end

  def test_should_update_lsd_decisionstyle
    put :update, :id => lsd_decisionstyles(:one).id, :lsd_decisionstyle => { }
    assert_redirected_to lsd_decisionstyle_path(assigns(:lsd_decisionstyle))
  end

  def test_should_destroy_lsd_decisionstyle
    assert_difference('LsdDecisionstyle.count', -1) do
      delete :destroy, :id => lsd_decisionstyles(:one).id
    end

    assert_redirected_to lsd_decisionstyles_path
  end
end
