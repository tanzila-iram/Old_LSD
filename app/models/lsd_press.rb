class LsdPress < ActiveRecord::Base
  #retrieve all press
  def self.listAll()
    find_by_sql(["SELECT * FROM lsd_presses P ORDER BY P.p_date DESC"])
  end #end

  #home press
  def self.homepress()
    res = find_by_sql(["SELECT P.p_logo, P.p_stars FROM lsd_presses P WHERE P.p_flag = 1"])
    res ? res[0] : ""
  end #end
end
