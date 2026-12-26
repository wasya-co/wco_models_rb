
Wco::Engine.routes.draw do
  root to: 'application#home'

  get '/error', to: 'application#error'

  namespace :api do
    get 'leads',            to: 'leads#index'
    get 'leads/by-email/:email', to: 'leads#by_email', constraints: { email: /[^\/]+/ }
    get 'leads/index_hash', to: 'leads#index_hash'

    get   'newspartials/:id/config',          to: 'newspartials#show_config',     as: :newspartial_config
    match 'newspartials/:id/generate-speech', to: 'newspartials#generate_speech', as: :newspartial_generate_speech, via: [ :get, :post ]
    match 'newspartials/:id/generate-video',  to: 'newspartials#generate_video',  as: :newspartial_generate_video,  via: [ :get, :post ]

    get 'newsproducer/canvas',         to: 'newsproducer#canvas'
    get 'newsproducer/canvas_minimal', to: 'newsproducer#canvas_minimal'
    # get 'newsproducer/studio_1',       to: 'newsproducer#studio_1'
    # get 'newsproducer/studio_green',       to: 'newsproducer#studio_green'
    get 'newsproducer/studio_blue',        to: 'newsproducer#studio_blue'
    get 'newsproducer/studio_fps',         to: 'newsproducer#studio_fps'
    # get 'newsproducer/studio_coc', to: 'newsproducer#studio_coc'
    # get 'newsproducer/studio_ra2', to: 'newsproducer#studio_ra2'


    match 'newsvideos/:id/generate-illustration', to: 'newsvideos#generate_illustration', as: :newsvideo_generate_illustration, via: [ :get, :post ]
    match 'newsvideos/:id/generate-video',        to: 'newsvideos#generate', as: :newsvideo_generate, via: [ :get, :post ]
    get   'newsvideos/:id',                       to: 'newsvideos#show',     as: :newsvideo, defaults: { format: :json }

    post  'reports',                to: 'reports#create'
    patch 'reports/:id/add-config', to: 'reports#add_config'
    resources :reports

    get 'tags', to: 'tags#index'

    post 'videos', to: 'videos#create'
  end

  get   'application/grapesjs',   to: 'application#grapesjs'
  get   'application/tinymce',    to: 'application#tinymce'
  get   'application/settings',   to: 'application#settings',      as: :settings
  post  'application/settings',   to: 'application#set_settings'
  get   'linkedin_sync',          to: 'application#linkedin_sync', as: :linkedin_sync
  match 'linkedin_cb',            to: 'application#linkedin_cb',   as: :linkedin_cb, via: [ :post, :get ]

  resources :assets
  # get 'assets/:id', to: 'assets#show', as: :asset

  post 'galleries/update', to: 'galleries#update_many', as: :update_galleries
  resources :galleries do
    post 'multiadd', :to => 'photos#j_create', :as => :multiadd
  end

  resources :headlines

  post 'invoices/send/:id',         to: 'invoices#email_send',         as: :send_invoice
  post 'invoices/cr-m/:leadset_id', to: 'invoices#create_monthly_pdf', as: :create_monthly_invoice_for_leadset
  post 'invoices/create-pdf',       to: 'invoices#create_pdf',         as: :create_invoice_pdf
  post 'invoices/create-stripe',    to: 'invoices#create_stripe',      as: :create_invoice_stripe
  get  'invoices/new_pdf',          to: 'invoices#new_pdf',            as: :new_invoice_pdf
  get  'invoices/new_stripe',       to: 'invoices#new_stripe',         as: :new_invoice_stripe
  post 'invoices/:id/send-stripe',  to: 'invoices#send_stripe',        as: :send_invoice_stripe
  resources :invoices

  get  'leads/new',    to: 'leads#new'
  get  'leads/import', to: 'leads#new_import', as: :new_leads
  post 'leads/import', to: 'leads#create_import'
  post 'leads/bulkop', to: 'leads#bulkop'
  get  'leads/:id',    to: 'leads#show', id: /[^\/]+/
  resources :leads
  resources :leadsets
  delete 'logs/bulkop', to: 'logs#bulkop', as: :logs_bulkop
  resources :logs

  resources :newsoverlay_configs
  resources :newsoverlays

  match 'newspartials/:id/generate-speech', to: 'newspartials#generate_speech', as: :newspartial_generate_speech, via: [ :get, :post ]
  ## @deprecated, just url to the studio_1 for now.
  match 'newspartials/:id/generate-video',  to: 'newspartials#generate_video',  as: :newspartial_generate_video,  via: [ :get, :post ]
  resources :newspartials



  resources :newsvideo_events

  match 'newsvideos/:id/generate-all',          to: 'newsvideos#generate_all',          as: :newsvideo_generate_all,          via: [ :get, :post ]
  match 'newsvideos/:id/generate-all-audio',    to: 'newsvideos#generate_all_audio',    as: :newsvideo_generate_all_audio,    via: [ :get, :post ]
  match 'newsvideos/:id/generate-all-video',    to: 'newsvideos#generate_all_video',    as: :newsvideo_generate_all_video,    via: [ :get, :post ]
  match 'newsvideos/:id/generate-combine',      to: 'newsvideos#generate_combine',      as: :newsvideo_generate_combine,      via: [ :get, :post ]
  match 'newsvideos/:id/generate-illustration', to: 'newsvideos#generate_illustration', as: :newsvideo_generate_illustration, via: [ :get, :post ]
  post  'newsvideos/:id/split',    to: 'newsvideos#split',    as: :split_newsvideo
  post  'newsvideos/:id/add-image-as-overlay', to: 'newsvideos#add_image_as_overlay'
  resources :newsvideos

  post 'office_action_templates',             to: 'office_action_templates#update'
  post 'office_action_templates/perform',     to: 'office_action_templates#perform', as: :oats_perform ## from the mailbox, the oat id is passed as a body param.
  post 'office_action_templates/:id/perform', to: 'office_action_templates#perform', as: :oat_perform
  get  'office_action_templates/:id/perform', to: 'office_action_templates#perform'
  resources :office_action_templates

  post 'office_actions/:id/run', to: 'office_actions#do_run', as: :run_office_action
  get  'office_actions/active', to: 'office_actions#index', defaults: { status: 'active' }, as: :active_office_actions
  resources :office_actions

  resources :prices
  resources :products
  resources :profiles
  post 'publishers/:id/do-run', to: 'publishers#do_run_any',  as: :run_publisher
  post 'publishers/do-run',     to: 'publishers#do_run_any',  as: :run_any_publisher
  resources :publishers

  post   'photos/update-ordering', to: 'galleries#update_ordering', as: :update_ordering_photos
  post   'photos/move',   to: 'photos#move',    as: :move_photos
  delete 'photos/delete', to: 'photos#destroy', as: :delete_photos
  resources :photos

  get   'reports',                 to: 'reports#index',       as: :reports,         defaults: { deleted: false }
  get   'reports/deleted',         to: 'reports#index',       as: :deleted_reports, defaults: { deleted: true } ## must be before resources, because 'deleted' is not an id.
  match 'reports/:id/to-linkedin', to: 'reports#to_linkedin', as: :report_to_linkedin, via: [ :get, :post ]
  match 'reports/:id/to-facebook', to: 'reports#to_facebook', as: :report_to_facebook, via: [ :get, :post ]
  match 'reports/:id/to-company-linkedin', to: 'reports#to_company_linkedin',          via: [ :get, :post ], as: :report_to_company_linkedin
  match 'reports/:id/rewrite',     to: 'reports#rewrite',     as: :report_rewrite,     via: [ :get, :post ]
  post  'reports/:id/md-to-html',  to: 'reports#md_to_html',  as: :report_md_to_html
  resources :reports

  post  'resource/update',          to: 'application#update_many', as: :update_many

  post 'sites/:id/check_sitemap', to: 'sites#check_sitemap', as: :check_sitemap
  resources :sites
  match 'sitemap_paths/:id/check', to: 'sitemap_paths#check', via: [ :get, :post ], as: :check_spath
  post  'sitemap_paths/:id/clear', to: 'sitemap_paths#clear', as: :clear_spath
  resources :sitemap_paths # , as: :spaths
  resources :subscriptions

  ## only one resource
  delete 'tags/remove/:id/from/:resource/:resource_id', to: 'tags#remove_from', as: :remove_tag_from
  post   'tags/add-to/:resource/:resource_id', to: 'tags#add_to', as: :add_tag_to
  ## many resources
  post   'tags/add-to-many/:resource',  to: 'tags#add_to_many',  as: :add_tag_to_many
  post   'tags/rm-from-many/:resource', to: 'tags#rm_from_many', as: :rm_tag_from_many
  get 'tags/new-for-sidebar', to: 'tags#new_for_sidebar', as: :new_sidebar_tag
  post 'tags/new-for-sidebar', to: 'tags#create_for_sidebar'
  get 'tags/:id/show2', to: 'tags#show', as: :tag_show2, defaults: { template: 'show2' }
  resources :tags

  get "toggle_theme", to: "application#toggle_theme"

  ## In order to have unsubscribes_url , unsubscribes must be in wco .
  get  'unsubscribes/analytics',            to: 'unsubscribes#analytics'
  get  'api/unsubscribes/by-token/:token',  to: 'unsubscribes#new', as: :unsubscribe_by_token
  post 'api/unsubscribes/by-token/:token',  to: 'unsubscribes#do_unsubscribe'
  resources :unsubscribes

  resources :videos

end
