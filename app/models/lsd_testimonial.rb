class LsdTestimonial < ActiveRecord::Base
   
  #retrieve all testimonials 
  def self.listAll(locale)
    find_by_sql(["SELECT T.t_testimonial, T.t_author FROM lsd_testimonials T WHERE T.lang='"+"#{locale}"+"' ORDER BY T.t_flag DESC"])
  end #end

  #home page testimonial
  def self.hometestimonial(locale)
    res = find_by_sql(["SELECT T.t_testimonial, T.t_author FROM lsd_testimonials T WHERE T.t_flag = 1 and T.lang='"+"#{locale}"+"'"])
    res ? res[0] : ""
  end #end
  
end
