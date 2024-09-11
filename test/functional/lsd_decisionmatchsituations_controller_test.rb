require 'test_helper'

class LsdDecisionmatchsituationsControllerTest < ActionController::TestCase
  def test_should_get_index
    get :index
    assert_response :success
    assert_not_nil assigns(:lsd_decisionmatchsituations)
  end

  def test_should_get_new
    get :new
    assert_response :success
  end

  def test_should_create_lsd_decisionmatchsituation
    assert_difference('LsdDecisionmatchsituation.count') do
      post :create, :lsd_decisionmatchsituation => { }
    end

    assert_redirected_to lsd_decisionmatchsituation_path(assigns(:lsd_decisionmatchsituation))
  end

  def test_should_show_lsd_decisionmatchsituation
    get :show, :id => lsd_decisionmatchsituations(:one).id
    assert_response :success
  end

  def test_should_get_edit
    get :edit, :id => lsd_decisionmatchsituations(:one).id
    assert_response :success
  end

  def test_should_update_lsd_decisionmatchsituation
    put :update, :id => lsd_decisionmatchsituations(:one).id, :lsd_decisionmatchsituation => { }
    assert_redirected_to lsd_decisionmatchsituation_path(assigns(:lsd_decisionmatchsituation))
  end

  def test_should_destroy_lsd_decisionmatchsituation
    assert_difference('LsdDecisionmatchsituation.count', -1) do
      delete :destroy, :id => lsd_decisionmatchsituations(:one).id
    end

    assert_redirected_to lsd_decisionmatchsituations_path
  end
end
