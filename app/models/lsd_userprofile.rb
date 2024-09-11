class LsdUserprofile < ActiveRecord::Base

  validates_presence_of     :up_birthday
  
  # countrecords return 1 if the user information is created or 0 in otherwise
  def self.existrecord(userid)    
      (count_by_sql(["SELECT count(id) FROM lsd_userprofiles WHERE id=#{userid}"]) > 0) ? true:false # LsdUserprofile.exists?(userid) ? 1 : 0
  end
 
  #retrieve the user informatión for presenting a resume
  def self.getresumerecord(userid)
    (count_by_sql(["SELECT count(id) FROM lsd_userprofiles WHERE id=#{userid}"])>0) ? find(userid) : nil
  end #end
  
  #retrieve the user informatión for presenting a resume
  def self.getuserpublicname(userid)
    res = find_by_sql(["SELECT up_publicname FROM lsd_userprofiles WHERE id=#{userid} LIMIT 1"])
    res ? res[0].up_publicname : ""
  end #end

  def self.birthday_year(yearArray)    
    count=0
    for i in Time.now.year-90 .. Time.now.year-14 do
      yearArray[count]=i
      count = count+1
    end

  end
  
  #retrieve the client promo code
  def self.find_promocode(code)
    res = find_by_sql(["SELECT promocode FROM lsd_clientpromocodes WHERE promocode='#{code}' LIMIT 1"])
    res.size>0 ? res[0].promocode : "foo"
  end

  
end #end class