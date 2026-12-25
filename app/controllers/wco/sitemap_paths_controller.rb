
class Wco::SitemapPathsController < Wco::ApplicationController

  before_action :fix_params, only: [ :create, :update ]

  def check
    @sitemap_path = Wco::SitemapPath.find params[:id]
    authorize! :check, @sitemap_path
    @sitemap_path.check
    redirect_to wco.sitemap_path_path(@sitemap_path)
  end

  def clear
    @sitemap_path = Wco::SitemapPath.find params[:id]
    authorize! :clear, @sitemap_path
    @sitemap_path.logs.destroy_all
    redirect_to request.referrer || sites_path(@sitemap_path.site)
  end

  def create
    authorize! :create, Wco::SitemapPath
    @sitemap_path = Wco::SitemapPath.new params[:sitemap_path].permit!

    if @sitemap_path.save
      flash_notice 'Success.'
      redirect_to wco.site_path(params[:sitemap_path][:site_id])
    else
      flash_alert "Could not save sitemap path: #{@sitemap_path.errors.full_messages}"

      # @site = Wco::Site.find( params[:sitemap_path][:site_id] )
      render 'new'
    end
  end

  def destroy
    @sitemap_path = Wco::SitemapPath.find params[:id]
    site_id = @sitemap_path.site_id
    authorize! :destroy, @sitemap_path
    if @sitemap_path.destroy
      flash_notice 'ok'
    else
      flash_alert 'No luck.'
    end
    redirect_to request.referrer || sites_path(site_id)
  end

  def edit
    @sitemap_path = Wco::SitemapPath.find params[:id]
    @site = @sitemap_path.site
    authorize! :edit, @sitemap_path
  end

  def new
    @site = Wco::Site.find( params[:site_id] )
    @sitemap_path = Wco::SitemapPath.new site: @site
    authorize! :new, @sitemap_path
  end

  def show
    @sitemap_path = Wco::SitemapPath.find params[:id]
    @site = @sitemap_path.site
    authorize! :show, @sitemap_path
  end


  def update
    @sitemap_path = Wco::SitemapPath.find params[:id]
    authorize! :update, @sitemap_path
    flag = @sitemap_path.update params[:sitemap_path].permit!
    if flag
      flash_notice 'Success'
      redirect_to site_path(@sitemap_path.site)
    else
      flash_alert 'No luck.'
      render action: 'edit'
    end

  end

  ##
  ## private
  ##
  private

  def fix_params
    if params[:sitemap_path][:selectors].present?
      params[:sitemap_path][:selectors] =  params[:sitemap_path][:selectors].split(',').strip
    else
      params[:sitemap_path][:selectors] = []
    end
  end


end

