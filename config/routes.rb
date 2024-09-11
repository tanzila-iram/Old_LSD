ActionController::Routing::Routes.draw do |map|  

  map.resources :lsd_users
  map.resource :lsd_session
  map.resources :lsd_goals
  map.resources :lsd_lifeprofiles
  map.resources :lsd_userprofiles
  map.resources :lsd_currentsituations
  map.resources :lsd_personalitytypes  
  map.resources :lsd_decisionstyles  
  map.resources :lsd_favoriteactivities
  map.resources :lsd_decisions
  map.resources :lsd_decisionalternatives
  map.resources :lsd_decisionfactors  
  map.resources :lsd_decisionscorefactors
  map.resources :lsd_decisionmatchgoals
  map.resources :lsd_decisionmatchsituations
  map.resources :lsd_decisionmatchpersonalities  
  map.resources :lsd_decisionmatchactivities
  map.resources :lsd_decisionpointofviews
  map.resources :lsd_decisionlifematches   #contains total life matches
  map.resources :lsd_decisionactionplans  
  map.resources :lsd_emailer
  
  # map user for retrieving user own question.
  map.connect 'lsd_users/show/user_question', :controller => 'lsd_users', :action => 'user_question'
  
  # map the personality type selection list for helping users.
  map.connect 'lsd_personalitytypes/new/helplist', :controller => 'lsd_personalitytypes', :action => 'helplist'
  map.connect 'lsd_personalitytypes/new/tiebreak', :controller => 'lsd_personalitytypes', :action => 'tiebreak'
  
  # map the favorite activities importance .
  map.connect 'lsd_favoriteactivities/new/importance', :controller => 'lsd_favoriteactivities', :action => 'importance'  
  
  # map the decision tools .
  map.connect 'lsd_decisions/new/tools', :controller => 'lsd_decisions', :action => 'tools'
  
  #map the decision process resume

  map.publicsummary '/decision-making/:decision_name/:decision_id', :controller => 'lsd_decisions', :action => 'show'
  
  map.connect 'lsd_decisions/show/activatedecision', :controller => 'lsd_decisions', :action => 'activatedecision'  
  map.connect 'lsd_decisions/show/decisionprocess', :controller => 'lsd_decisions', :action => 'decisionprocess'  
  map.connect 'lsd_decisions/show/simonsays', :controller => 'lsd_decisions', :action => 'simonsays'  
  map.connect 'lsd_decisions/show/decisionsummary', :controller => 'lsd_decisions', :action => 'decisionsummary'
  map.connect 'lsd_decisions/show/decisiongoto', :controller => 'lsd_decisions', :action => 'decisiongoto'
  map.connect 'lsd_decisions/show/decisionsave', :controller => 'lsd_decisions', :action => 'decisionsave'
  map.connect 'lsd_decisions/show/decisionoutcome', :controller => 'lsd_decisions', :action => 'decisionoutcome'
  map.connect 'lsd_decisions/show/recommendsimon', :controller => 'lsd_decisions', :action => 'recommendsimon'
  map.connect 'lsd_decisions/show/decisionresources', :controller => 'lsd_decisions', :action => 'decisionresources'
  
  # map the decision factors importance .
  map.connect 'lsd_decisionfactors/new/importance', :controller => 'lsd_decisionfactors', :action => 'importance'  
  
  # map the emails options
  map.connect 'lsd_emailer/new/recommendsimon', :controller => 'lsd_emailer', :action => 'recommendsimon'    
  map.connect 'lsd_emailer/show/lifeprofile', :controller => 'lsd_emailer', :action => 'lifeprofile'  
  map.connect 'lsd_emailer/show/decisionsummary', :controller => 'lsd_emailer', :action => 'decisionsummary'  
  map.connect 'lsd_emailer/show/decisionactionplan', :controller => 'lsd_emailer', :action => 'decisionactionplan'  

  # map the forgot password and activate account
  map.connect 'lsd_users/show/forgotpassword', :controller => 'lsd_users', :action => 'forgotpassword'
  map.connect 'lsd_users/show/activatemessage', :controller => 'lsd_users', :action => 'activatemessage'  
  map.activate '/activate/:activation_code', :controller => 'lsd_users', :action => 'activate', :activation_code => nil

  # map user for retrieving user promo code.
  map.connect 'lsd_userprofiles/show/client_promocode', :controller => 'lsd_userprofiles', :action => 'client_promocode'

  #new jucachap [map to show the script facebook connect]
  map.connect '/xd_receiver.htm', :controller => 'lsd_sessions', :action => 'xd_receiver'
  map.connect '/fb_session', :controller => 'lsd_sessions', :action => 'fb_session'


  # The priority is based upon order of creation: first created -> highest priority.

  # Sample of regular route:
  #   map.connect 'products/:id', :controller => 'catalog', :action => 'view'
  # Keep in mind you can assign values other than :controller and :action

  # Sample of named route:
  #   map.purchase 'products/:id/purchase', :controller => 'catalog', :action => 'purchase'
  # This route can be invoked with purchase_url(:id => product.id)

  # Sample resource route (maps HTTP verbs to controller actions automatically):
  #   map.resources :products

  # Sample resource route with options:
  #   map.resources :products, :member => { :short => :get, :toggle => :post }, :collection => { :sold => :get }

  # Sample resource route with sub-resources:
  #   map.resources :products, :has_many => [ :comments, :sales ], :has_one => :seller
  
  # Sample resource route with more complex sub-resources
  #   map.resources :products do |products|
  #     products.resources :comments
  #     products.resources :sales, :collection => { :recent => :get }
  #   end

  # Sample resource route within a namespace:
  #   map.namespace :admin do |admin|
  #     # Directs /admin/products/* to Admin::ProductsController (app/controllers/admin/products_controller.rb)
  #     admin.resources :products
  #   end

  # You can have the root of your site routed with map.root -- just remember to delete public/index.html.
   map.root :controller => "pages"
   
   map.checklists '/decision-help/checklists', :controller => 'pages', :action => 'checklists'
   map.helpothers '/online-simon-community/decisions', :controller => 'pages', :action => 'helpothers' #public decisions
   map.othersimonities '/decision-tools/testimonials', :controller => 'pages', :action => 'othersimonities' #testimonials
   map.simonspoll '/community-decisions/simonites-say', :controller => 'pages', :action => 'simonspoll'
   map.simonresources '/college-career-money-decision/resources', :controller => 'pages', :action => 'resources'
   map.contactus '/decision-making-team/contact', :controller => 'pages', :action => 'contactus'
   map.about '/decision-making-experts/team', :controller => 'pages', :action => 'about'
   map.promise '/decision-help-advice/simon', :controller => 'pages', :action => 'promise'
   map.privacy '/decision-making/privacy', :controller => 'pages', :action => 'privacy'
   map.terms '/decision-making-tools/terms', :controller => 'pages', :action => 'terms'
   map.simonrules '/decision-making-tools/rules', :controller => 'pages', :action => 'simonrules'
   map.features '/decision-tools/features', :controller => 'pages', :action => 'features'
   map.press '/decision-media-coverage/press', :controller => 'pages', :action => 'press'

  # See how all your routes lay out with "rake routes"

  # Install the default routes as the lowest priority.
  # Note: These default routes make all actions in every controller accessible via GET requests. You should
  # consider removing the them or commenting them out if you're using named routes and resources.
  map.connect ':controller/:action/:id'
  map.connect ':controller/:action/:id.:format'
end
