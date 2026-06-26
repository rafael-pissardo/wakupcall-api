class ApplicationMailer < ActionMailer::Base
  default from: -> { ENV.fetch("MAILER_FROM", "hello@wakupcall.app") }
  layout "mailer"
end
