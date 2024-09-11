class LsdGoal < ActiveRecord::Base

# countrecords return 1 if the user information is created or 0 in otherwise
  def self.countrecords(userid)    
     count_by_sql(["SELECT count(id) FROM lsd_goals WHERE lsd_users_id = "+userid.to_s])     
  end
  
  #retrieve the user informatión for presenting a resume
  def self.getresumerecord(userid)
    g = LsdGoal.find_by_sql(["SELECT id, g_goals, g_goalprogress FROM lsd_goals WHERE lsd_users_id = "+userid.to_s]) #find(:all) find_by_lsd_users_id(userid)
    g ? g : nil
  end #end

  #retrieve all user goals informatión 
  def self.listAll(userid)
    res = LsdGoal.find_by_sql(["SELECT * FROM lsd_goals WHERE lsd_users_id = "+userid.to_s+" ORDER BY g_importance ASC"])
    res ? res : nil
  end #end

end
