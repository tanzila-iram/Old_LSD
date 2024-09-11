class LsdSimonmessage < ActiveRecord::Base
  #get all tips
  def self.getHomeMessage(lang)
    res = find_by_sql("SELECT `show`, `#{lang}` as msg FROM lsd_simonmessages WHERE id = 1")
    res[0]
  end
  
end