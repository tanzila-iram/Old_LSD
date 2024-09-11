class LsdDecisionstyle < ActiveRecord::Base

# countrecords return 1 if the user information is created or 0 in otherwise
  def self.countrecords(userid)    
     count_by_sql(["SELECT count(id) FROM lsd_decisionstyles WHERE lsd_users_id = "+userid.to_s])
  end

  #retrieve the user informatión for presenting a resume
  def self.getresumerecord(userid)
    ds = find_by_lsd_users_id(userid.to_s)
    ds ? ds : nil
  end #end
  
  #retrieve the decision style
  def self.getdecisionstyle(userid)
    @temp = LsdDecisionstyle.find_by_sql(["SELECT ds_style FROM lsd_decisionstyles WHERE lsd_users_id="+userid.to_s])
    @temp.empty? ? "" : @temp[0][:ds_style]
  end
end
