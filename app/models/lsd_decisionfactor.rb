class LsdDecisionfactor < ActiveRecord::Base

  # countrecords return count if the user information is created or 0 in otherwise
  def self.countrecords(decisionid)
     count_by_sql(["SELECT count(id) FROM lsd_decisionfactors WHERE lsd_decisions_id = "+decisionid.to_s])     
  end
    
  def self.factorsId(decisionid)    
     res = find_by_sql(["SELECT id FROM lsd_decisionfactors WHERE lsd_decisions_id = "+decisionid.to_s])
     res ? res : nil
  end

  def self.listAll(decisionid)
    res = find_by_sql(["SELECT * FROM lsd_decisionfactors WHERE lsd_decisions_id = "+decisionid.to_s+" ORDER BY df_importance DESC"]) 
    res ? res : nil
  end
  
  #update imporance for the selected factor
  def self.updateimportance(factor, importance)
    update_all("df_importance = #{importance}", "id=#{factor}")
  end
  
  #reduce the importance value (-1) for all factor's decision
  def self.updateimportancevalues(decision, importancedeleted)
    update_all("df_importance = df_importance-#{1}", "lsd_decisions_id=#{decision} and df_importance>#{importancedeleted}")
  end

  #return the decisionfactor Id for storing in session
  def returnLastFactorId
    id
  end
  
  #10-12-2009 :: para iPhone
  #recupera el listado de los id y nombres que estan en la base de datos de tal forma que se pueda hacer la busqueda sin consulta a la bd
  def self.getActualDBFactors(decisionid)
    res = find_by_sql(["SELECT id, df_name FROM lsd_decisionfactors WHERE lsd_decisions_id = #{decisionid}"])
    temp = Hash.new
    temp["id"] = Array.new
    temp["name"] = Array.new
    for factor in res do
      temp["id"] << factor.id
      temp["name"] << factor.df_name
    end
    temp
  end

end
