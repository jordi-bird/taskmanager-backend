Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins 'http://localhost:3001'  # React s'executa al port 3001
    resource '*', 
      headers: :any,
      methods: [:get, :post, :put, :patch, :delete, :options, :head],      
      credentials: true
  end
end