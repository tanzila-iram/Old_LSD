class LsdSimontip < ActiveRecord::Base
  #get all tips
  def self.listAll(lang)
    find_by_sql("SELECT st_tip FROM lsd_simontips WHERE lang LIKE '#{lang}'")
  end
  
end
