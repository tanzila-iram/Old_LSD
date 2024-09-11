class LsdCurrentsituation < ActiveRecord::Base

# countrecords return 1 if the user information is created or 0 in otherwise
  def self.countrecords(userid)    
     count_by_sql(["SELECT count(id) FROM lsd_currentsituations WHERE lsd_users_id = "+userid.to_s])     
  end #end countrecords

  #retrieve the user informatión for presenting a resume
  def self.getresumerecord(userid)
    res = LsdCurrentsituation.find_by_sql(["SELECT id, cs_currentsituation FROM lsd_currentsituations WHERE lsd_users_id = "+userid.to_s]) # find_by_lsd_users_id(userid.to_s)
    res ? res : nil
  end #end
  
  #retrieve the user informatión for presenting a resume
  def self.listAll(userid)
    res = LsdCurrentsituation.find_by_sql(["SELECT * FROM lsd_currentsituations WHERE lsd_users_id = "+userid.to_s])
    res ? res : nil
  end #end

end
