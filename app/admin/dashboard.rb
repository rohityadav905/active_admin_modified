ActiveAdmin.register_page "Dashboard" do

  menu priority: 1, label: proc{ I18n.t("active_admin.dashboard") }
  
  # total = Student.where(status: 'enrolled').count
  content title: "#{APP_CONFIG['name']}" do
    # div class: "blank_slate_container", id: "dashboard_default_message" do
    #   span class: "blank_slate" do
    #     h3 "welcome to #{APP_CONFIG['name']}"
    #     h3 "there are a total of #{Student.all.count} registerted"
    #     # span I18n.t("active_admin.dashboard_welcome.welcome")
    #     # small I18n.t("active_admin.dashboard_welcome.call_to_action")
    #   end
    # end

    #Here is an example of a simple dashboard with columns and panels.
    if current_user.admin?
        columns do
    column do
      panel "Attendance for #{Date.today.to_formatted_s(:long_ordinal)}" do
        render partial: 'attendance'
      end
    end
      # panel "Last 5 Incidents" do
      #   ol do
      #       Incident.order('id desc').limit(5).map do |incident|
      #        h4 li link_to( "#{incident.incident_type} for #{incident.student.try(:first_name)} #{incident.student.try(:last_name)}", admin_incident_path(incident))
      #       end
      #       h5 link_to("View all", admin_incidents_path)
      #     end
      # end
    
    #column do
    #   panel "Last 5 rewards given" do
    #             ol do
    #         Reward.order('id desc').limit(5).map do |reward|
    #          h4 li link_to( "#{reward.student.try(:first_name)} #{reward.student.try(:last_name)}", admin_reward_path(reward))
    #         end
    #         h5 link_to("View all", admin_rewards_path)
    #       end
    #   end
    # end
        column do
      panel "Recently added parents" do
          ol do
            Parent.order('id desc').limit(5).map do |parent|
             h4 li link_to("#{parent.name}", admin_parent_path(parent))
            end
            h5 link_to("View all", admin_parents_path)
          end
      end
    end
    column do
      panel "Recently added students" do
          ol do
            Student.order('id desc').limit(5).map do |student|
             h4 li link_to("#{student.display_name}", admin_student_path(student))
            end
            h5 link_to("View all", admin_students_path)
          end
      end
    end

  end
  columns do
    column do
      panel "Total Parents & Students" do
        render partial: 'totalps'
      end
    end
        column do
      panel "Total Teachers, Classrooms & Logins" do
        render partial: 'totaltlu'
      end
    end
  end
  #         column do
  #       panel "Payment about to expire" do            
  #         ol do
  #           Payment.where('payment_until > ? and payment_until <= ?', Date.today.to_date, 1.week.from_now.to_date).last(5).map do |payment|
  #           h4 li link_to( "#{payment.student.first_name} #{payment.student.last_name}", admin_payment_path(payment))
  #           end
  #         end
  #     end
  #   end
  #end
  columns do
    column do
      panel "Total students by status" do
        render partial: 'status'
      end
    end

    column do
      panel "Total students by ethnicity" do
        render partial: 'ethnicity'
      end
    end
  end

columns do
        column do
     panel "Total students by classroom" do
      render partial: 'class'
      end
    end
end 

  columns do

      column do
     panel "Total Students by Types" do
      render partial: 'student_type'
      end
    end
    column do
      panel "Total students by gender" do
        render partial: 'charts'
      end
    end
   end 

    columns do
    column do
      panel "Total payment by type (£)" do
        render partial: 'payment'
      end
    end

    column do
      panel "Methods of payment" do
        render partial: 'payment_type'
      end
    end
  end
else

  h2 "#{current_user.username.capitalize}, Assalamu’alaikum warahmatullahi wabarakatuh."

    columns do
      column do
        panel "Lastest 5 Incidents" do
          ul do
            incident_list.order('created_at asc').last(5).map do |incident|
              h4  li link_to(truncate(incident.description, omision: "....", length: 100), admin_incident_path(incident))
            end
          end
        end
      end
    end 
end #end if

  end # content
end
