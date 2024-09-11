require 'test_helper'

class LsdDecisionfactorsControllerTest < ActionController::TestCase
  def test_should_get_index
    get :index
    assert_response :success
    assert_not_nil assigns(:lsd_decisionfactors)
  end

  def test_should_get_new
    get :new
    assert_response :success
  end

  def test_should_create_lsd_decisionfactor
    assert_difference('LsdDecisionfactor.count') do
      post :create, :lsd_decisionfactor => { }
    end

    assert_redirected_to lsd_decisionfactor_path(assigns(:lsd_decisionfactor))
  end

  def test_should_show_lsd_decisionfactor
    get :show, :id => lsd_decisionfactors(:one).id
    assert_response :success
  end

  def test_should_get_edit
    get :edit, :id => lsd_decisionfactors(:one).id
    assert_response :success
  end

  def test_should_update_lsd_decisionfactor
    put :update, :id => lsd_decisionfactors(:one).id, :lsd_decisionfactor => { }
    assert_redirected_to lsd_decisionfactor_path(assigns(:lsd_decisionfactor))
  end

  def test_should_destroy_lsd_decisionfactor
    assert_difference('LsdDecisionfactor.count', -1) do
      delete :destroy, :id => lsd_decisionfactors(:one).id
    end

    assert_redirected_to lsd_decisionfactors_path
  end
end
