require 'test_helper'

class LsdDecisionsControllerTest < ActionController::TestCase
  def test_should_get_index
    get :index
    assert_response :success
    assert_not_nil assigns(:lsd_decisions)
  end

  def test_should_get_new
    get :new
    assert_response :success
  end

  def test_should_create_lsd_decision
    assert_difference('LsdDecision.count') do
      post :create, :lsd_decision => { }
    end

    assert_redirected_to lsd_decision_path(assigns(:lsd_decision))
  end

  def test_should_show_lsd_decision
    get :show, :id => lsd_decisions(:one).id
    assert_response :success
  end

  def test_should_get_edit
    get :edit, :id => lsd_decisions(:one).id
    assert_response :success
  end

  def test_should_update_lsd_decision
    put :update, :id => lsd_decisions(:one).id, :lsd_decision => { }
    assert_redirected_to lsd_decision_path(assigns(:lsd_decision))
  end

  def test_should_destroy_lsd_decision
    assert_difference('LsdDecision.count', -1) do
      delete :destroy, :id => lsd_decisions(:one).id
    end

    assert_redirected_to lsd_decisions_path
  end
end
