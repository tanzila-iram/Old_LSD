class LsdDecisionalternative < ActiveRecord::Base

  @@alter = ""
 
#esta por integridad referencial en la BD
#  has_one :lsd_decisionlifematch, :dependent => :destroy, :foreign_key=>"lsd_decisionalternative_id"  
  
  after_save :returnLastAlternativeId
  
  # countrecords return count if the user information is created or 0 in otherwise
  def self.countrecords(decisionid)
     count_by_sql(["SELECT count(id) FROM lsd_decisionalternatives WHERE lsd_decisions_id = "+decisionid.to_s])     
  end
  
  def self.listAll(decisionid)
    res = find_by_sql(["SELECT * FROM lsd_decisionalternatives WHERE lsd_decisions_id = "+decisionid.to_s]) 
    res ? res : nil
  end
   
 #return the decision Id for storing in session
  def returnLastAlternativeId
    id
  end
  
  # insert the alternatives into lifematch table
  def self.insertAlternativeLifeMatch(alternative, decision)
    @lifematch = LsdDecisionlifematch.new(:lsd_decisionalternative_id => "#{alternative}", :lsd_decisions_id => "#{decision}" )
    @lifematch.save
  end

  # insert the alternatives into lifematch table
  def self.destroyAlternativeLifeMatch(alternative)
    @lifematch = LsdDecisionlifematch.find_by_lsd_decisionalternatives_id(alternative)
    @lifematch.destroy(@lifematch)
  end

  #10-12-2009 :: para iPhone
  #recupera el listado de los id y nombres que estan en la base de datos de tal forma que se pueda hacer la busqueda sin consulta a la bd
  def self.getActualDBAlternatives(decisionid)
    res = find_by_sql(["SELECT id, da_name FROM lsd_decisionalternatives WHERE lsd_decisions_id = #{decisionid}"])
    temp = Hash.new
    temp["id"] = Array.new
    temp["name"] = Array.new
    for alternative in res do
      temp["id"] << alternative.id
      temp["name"] << alternative.da_name
    end
    temp
  end
  

  def LsdDecisionalternative.getAlter
    @@alter
  end

  def LsdDecisionalternative.setAlter(alt1)
    @@alter = alt1
    true
  end

  def self.get_total_alternatives_used
    find_by_sql("SELECT DISTINCT Count(lsd_decisionalternatives.da_name) AS total FROM lsd_decisionalternatives")[0]
  end

end
