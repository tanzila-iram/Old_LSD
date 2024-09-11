class LsdPersonalitytype < ActiveRecord::Base

# countrecords return 1 if the user information is created or 0 in otherwise
  def self.countrecords(userid)    
     count_by_sql(["SELECT count(id) FROM lsd_personalitytypes WHERE lsd_users_id = "+userid.to_s])     
  end
  
  #retrieve the user informatión for presenting a resume
  def self.getresumerecord(userid)
    res = find_by_lsd_users_id(userid.to_s)
    res ? res : nil
  end #end
  
   #retrieve the decision style
  def self.getpersonalitytype(userid)
    @temp = LsdPersonalitytype.find_by_sql(["SELECT pt_dominanttype, pt_alternativetype, pt_tieparams FROM lsd_personalitytypes WHERE lsd_users_id="+userid.to_s])
    @temp.empty? ? "" : @temp
  end
  
end
