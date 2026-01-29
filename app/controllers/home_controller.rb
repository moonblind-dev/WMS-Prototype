class HomeController < ApplicationController
  skip_before_action :verify_authenticity_token
  layout false

  def index
    ctx = view_context
    html = <<~HTML
      <!DOCTYPE html>
      <html lang="ko">
      <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <meta name="csrf-token" content="#{form_authenticity_token}">
        <title>WMS - 창고관리시스템</title>
        #{ctx.vite_client_tag}
        #{ctx.vite_stylesheet_tag 'application', media: 'all'}
      </head>
      <body class="antialiased">
        <div id="app"></div>
        #{ctx.vite_javascript_tag 'application'}
      </body>
      </html>
    HTML
    render html: html.html_safe
  end
end
