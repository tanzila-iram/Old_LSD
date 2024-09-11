require 'test_helper'

class LsdDecisionlifematchesControllerTest < ActionController::TestCase
  def test_should_get_index
    get :index
    assert_response :success
    assert_not_nil assigns(:lsd_decisionlifematches)
  end

  def test_should_get_new
    get :new
    assert_response :success
  end

  def test_should_create_lsd_decisionlifematch
    assert_difference('LsdDecisionlifematch.count') do
      post :create, :lsd_decisionlifematch => { }
    end

    assert_redirected_to lsd_decisionlifematch_path(assigns(:lsd_decisionlifematch))
  end

  def test_should_show_lsd_decisionlifematch
    get :show, :id => lsd_decisionlifematches(:one).id
    assert_response :success
  end

  def test_should_get_edit
    get :edit, :id => lsd_decisionlifematches(:one).id
    assert_response :success
  end

  def test_should_update_lsd_decisionlifematch
    put :update, :id => lsd_decisionlifematches(:one).id, :lsd_decisionlifematch => { }
    assert_redirected_to lsd_decisionlifematch_path(assigns(:lsd_decisionlifematch))
  end

  def test_should_destroy_lsd_decisionlifematch
    assert_difference('LsdDecisionlifematch.count', -1) do
      delete :destroy, :id => lsd_decisionlifematches(:one).id
    end

    assert_redirected_to lsd_decisionlifematches_path
  end
end
