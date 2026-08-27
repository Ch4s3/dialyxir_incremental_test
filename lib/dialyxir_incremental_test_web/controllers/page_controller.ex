defmodule DialyxirIncrementalTestWeb.PageController do
  use DialyxirIncrementalTestWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
