class LsdSimonpoll < ActiveRecord::Base
  
  #retrieve poll code for homepage
  def self.listAll(locale)
    #find_by_sql(["SELECT SP.sp_pollcode FROM lsd_simonpolls SP WHERE SP.sp_language='"+"#{locale}"+"' ORDER BY SP.sp_home_flag LIMIT 3"])
    order = locale=="en-US" ? "ASC" : "DESC"
    find_by_sql(["SELECT SP.sp_pollcode FROM lsd_simonpolls SP ORDER BY SP.id #{order}"])
  end #end
  
end
