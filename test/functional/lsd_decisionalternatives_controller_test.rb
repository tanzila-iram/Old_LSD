require 'test_helper'

class LsdDecisionalternativesControllerTest < ActionController::TestCase
  def test_should_get_index
    get :index
    assert_response :success
    assert_not_nil assigns(:lsd_decisionalternatives)
  end

  def test_should_get_new
    get :new
    assert_response :success
  end

  def test_should_create_lsd_decisionalternative
    assert_difference('LsdDecisionalternative.count') do
      post :create, :lsd_decisionalternative => { }
    end

    assert_redirected_to lsd_decisionalternative_path(assigns(:lsd_decisionalternative))
  end

  def test_should_show_lsd_decisionalternative
    get :show, :id => lsd_decisionalternatives(:one).id
    assert_response :success
  end

  def test_should_get_edit
    get :edit, :id => lsd_decisionalternatives(:one).id
    assert_response :success
  end

  def test_should_update_lsd_decisionalternative
    put :update, :id => lsd_decisionalternatives(:one).id, :lsd_decisionalternative => { }
    assert_redirected_to lsd_decisionalternative_path(assigns(:lsd_decisionalternative))
  end

  def test_should_destroy_lsd_decisionalternative
    assert_difference('LsdDecisionalternative.count', -1) do
      delete :destroy, :id => lsd_decisionalternatives(:one).id
    end

    assert_redirected_to lsd_decisionalternatives_path
  end
end
