require 'test_helper'

class LsdDecisionscorefactorsControllerTest < ActionController::TestCase
  def test_should_get_index
    get :index
    assert_response :success
    assert_not_nil assigns(:lsd_decisionscorefactors)
  end

  def test_should_get_new
    get :new
    assert_response :success
  end

  def test_should_create_lsd_decisionscorefactor
    assert_difference('LsdDecisionscorefactor.count') do
      post :create, :lsd_decisionscorefactor => { }
    end

    assert_redirected_to lsd_decisionscorefactor_path(assigns(:lsd_decisionscorefactor))
  end

  def test_should_show_lsd_decisionscorefactor
    get :show, :id => lsd_decisionscorefactors(:one).id
    assert_response :success
  end

  def test_should_get_edit
    get :edit, :id => lsd_decisionscorefactors(:one).id
    assert_response :success
  end

  def test_should_update_lsd_decisionscorefactor
    put :update, :id => lsd_decisionscorefactors(:one).id, :lsd_decisionscorefactor => { }
    assert_redirected_to lsd_decisionscorefactor_path(assigns(:lsd_decisionscorefactor))
  end

  def test_should_destroy_lsd_decisionscorefactor
    assert_difference('LsdDecisionscorefactor.count', -1) do
      delete :destroy, :id => lsd_decisionscorefactors(:one).id
    end

    assert_redirected_to lsd_decisionscorefactors_path
  end
end
