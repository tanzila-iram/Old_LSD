class LsdFavoriteactivity < ActiveRecord::Base
   
#  serialize :fa_name  
#  before_save :serialize_activities
  
#   attr_accessible :activity2, :activity3
  
# countrecords return 1 if the user information is created or 0 in otherwise
  def self.countrecords(userid)    
     count_by_sql(["SELECT count(id) FROM lsd_favoriteactivities WHERE lsd_users_id = #{userid}"])     
  end
  
  #retrieve the user informatión for presenting a resume
  def self.getresumerecord(userid)
    fa = find_by_sql(["SELECT fa_name FROM lsd_favoriteactivities WHERE lsd_users_id = #{userid} ORDER BY fa_importance DESC"])
    fa ? fa : nil
  end #end
  
  #retrieve all user activities informatión 
  def self.listAll(userid)
    res = find_by_sql(["SELECT * FROM lsd_favoriteactivities WHERE lsd_users_id = #{userid} ORDER BY fa_importance DESC"])
    res ? res : nil
  end #end
    
  #update imporance for the selected factor
  def self.updateimportance(activity, importance)
    update_all("fa_importance = #{importance}", "id=#{activity}")
  end
  
end
