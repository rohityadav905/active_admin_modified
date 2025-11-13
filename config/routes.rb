Rails.application.routes.draw do
  mount Ckeditor::Engine => '/ckeditor'
  get 'calender/show'

  devise_for :users, ActiveAdmin::Devise.config
  # resources :teachers
  ActiveAdmin.routes(self)

  # resources :parents
  # resources :students
  # The priority is based upon order of creation: first created -> highest priority.
  # See how all your routes lay out with "rake routes".

  # You can have the root of your site routed with "root"
  root 'admin/dashboard#index'
  get 'get_student_reports' => 'parents#get_student_reports'
  get 'get_student_yearly_reports' => 'parents#get_student_yearly_reports'
  get 'get_level_yearly_reports' => 'parents#get_level_yearly_reports'
  get 'get_values' => 'levels#get_values'
  get 'student_register' => 'levels#student_register'  
  get 'get_level_reports' => 'parents#get_level_reports'
  get 'level_students_payment_report' => 'payment_reports#level_students_payment_report'
  get 'audit_logs' => 'admin/audit_logs#index'
  get 'student_outstanding_payment' => 'payment_reports#student_outstanding_payment'
  get 'student_payment_report' => 'payment_reports#student_payment_report'
  get 'classroom_payment_report_pdf' => 'payment_reports#classroom_payment_report_pdf' 
  get 'outstanding_payement_report_pdf' => 'payment_reports#outstanding_payement_report_pdf'
  get 'student_payment_report_pdf' => 'payment_reports#student_payment_report_pdf' 
  get 'event_calender' => 'calendars#event_calender'
  get 'event_calender_pdf' => 'calendars#event_calender_pdf'
  get 'test_logs' => 'admin/test_logs#index'
  get 'level_pdf' => 'calendars#level_pdf'
  get 'check_parent_number' => 'parents#check_parent_number'
  get 'show_letters' => 'calendars#show_letters'
  get 'letter_pdf' => 'calendars#letter_pdf'
  get 'parent_letter_pdf' => 'calendars#parent_letter_pdf'
  get 'student_letter_pdf' => 'calendars#student_letter_pdf'
  
  # Example of regular route:
  #   get 'products/:id' => 'catalog#view'

  # Example of named route that can be invoked with purchase_url(id: product.id)
  #   get 'products/:id/purchase' => 'catalog#purchase', as: :purchase

  # Example resource route (maps HTTP verbs to controller actions automatically):
  #   resources :products
  # Example resource route with options:
  #   resources :products do
  #     member do
  #       get 'short'
  #       post 'toggle'
  #     end
  #
  #     collection do
  #       get 'sold'
  #     end
  #   end

  # Example resource route with sub-resources:
  #   resources :products do
  #     resources :comments, :sales
  #     resource :seller
  #   end

  # Example resource route with more complex sub-resources:
  #   resources :products do
  #     resources :comments
  #     resources :sales do
  #       get 'recent', on: :collection
  #     end
  #   end

  # Example resource route with concerns:
  #   concern :toggleable do
  #     post 'toggle'
  #   end
  #   resources :posts, concerns: :toggleable
  #   resources :photos, concerns: :toggleable

  # Example resource route within a namespace:
  #   namespace :admin do
  #     # Directs /admin/products/* to Admin::ProductsController
  #     # (app/controllers/admin/products_controller.rb)
  #     resources :products
  #   end
end
