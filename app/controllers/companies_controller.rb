class CompaniesController < ApplicationController
  before_action :set_company, only: [:show, :edit, :update, :destroy]

  def index
    @companies = Company.all
    # find all Company rows
    # render companies/index view
  end

  def show
    # puts "---------"
    # params["id"]
    # puts "---------"
    # puts @company
    # find a Company
    # render companies/show view with details about Company
  end

  def new
    @company = Company.new
    # render view with new Company form
  end

  def create
    @company = Company.new(company_params)
    if @company.save
      flash[:notice] = "Company Created"
      redirect_to company_path(@company)
    else
      flash[:alert] = "Company Not Created"
      render :new, status: :unprocessable_entity
    end
  end

  private

  def set_company
    @company = Company.find_by({"id" => params["id"]})
  end

  def company_params
    params.require(:company).permit(:name, :city, :state, :url)
  end

  def edit
    # render view with edit Company form
  end

  def update
    if @company.update(company_params)
      flash[:notice] = "Company Updated"
      redirect_to company_path(@company)
    else
      flash[:alert] = "Company Not Updated"
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @company.destroy
    flash[:notice] = "Company Deleted"
    redirect_to companies_path
  end

end
