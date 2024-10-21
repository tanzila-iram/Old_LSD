# Settings specified here will take precedence over those in config/environment.rb
is_development = ENV['RAILS_ENV'] == 'development'
# In the development environment your application's code is reloaded on
# every request.  This slows down response time but is perfect for development
# since you don't have to restart the webserver when you make code changes.
config.cache_classes = !is_development #set to true for production env

# Log error messages when you accidentally call methods on nil.
config.whiny_nils = true

# Show full error reports and disable caching
config.action_controller.consider_all_requests_local = is_development #set to true for development environment
config.action_view.debug_rjs                         = true
config.action_controller.perform_caching             = !is_development #set to true for production env

# Don't care if the mailer can't send
config.action_mailer.raise_delivery_errors = false

if is_development
  begin
    require 'ruby-debug'
    Debugger.start
  rescue LoadError
    puts "ruby-debug gem not available. Please install it by running 'gem install ruby-debug'"
  end
end
