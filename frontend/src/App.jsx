import { useState, useEffect } from 'react'
import './index.css'

function App() {
  const [forecasts, setForecasts] = useState([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    // Determine the API URL based on environment.
    // Replace the fallback with the backend App Service URL from Terraform output!
    const apiUrl = import.meta.env.VITE_API_URL || 'https://studentproject-backend-app.azurewebsites.net'
    
    fetch(`${apiUrl}/api/weatherforecast`)
      .then(res => res.json())
      .then(data => {
        setForecasts(data)
        setLoading(false)
      })
      .catch(err => {
        console.error('Error fetching data:', err)
        setLoading(false)
      })
  }, [])

  return (
    <div style={{ padding: '2rem', width: '100%', maxWidth: '800px', margin: '0 auto' }}>
      <h1>Weather Forecast (Fullstack Azure)</h1>
      <p style={{ textAlign: 'center', marginBottom: '2rem' }}>
        This is a React frontend fetching data from an ASP.NET Core backend!
      </p>

      {loading ? (
        <p style={{ textAlign: 'center' }}>Loading from backend...</p>
      ) : (
        <div style={{ display: 'grid', gap: '1rem' }}>
          {forecasts.length > 0 ? forecasts.map((forecast, index) => (
            <div key={index} style={{ 
              padding: '1rem', 
              border: '1px solid #444', 
              borderRadius: '8px',
              backgroundColor: '#333'
            }}>
              <h3>{forecast.date}</h3>
              <p>Temperature: {forecast.temperatureC}°C / {forecast.temperatureF}°F</p>
              <p>Summary: {forecast.summary}</p>
            </div>
          )) : (
            <p style={{ textAlign: 'center', color: '#ff6b6b' }}>Failed to load data. Ensure backend is running and CORS is configured.</p>
          )}
        </div>
      )}
    </div>
  )
}

export default App
