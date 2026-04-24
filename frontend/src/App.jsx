import { useState, useEffect } from 'react'
import './App.css'

function App() {
  const [backendStatus, setBackendStatus] = useState('Loading...')

  useEffect(() => {
    // Try to connect to backend
    const checkBackend = async () => {
      try {
        const response = await fetch('http://localhost:5000/health')
        const data = await response.json()
        setBackendStatus(`✅ Backend Connected: ${data.message}`)
      } catch (error) {
        setBackendStatus('⚠️ Backend not responding')
      }
    }

    checkBackend()
  }, [])

  return (
    <div className="container">
      <h1>🐾 VetClinic Management System</h1>
      <div className="status-card">
        <h2>System Status</h2>
        <p>{backendStatus}</p>
      </div>
      <div className="info-card">
        <h3>Welcome to Development</h3>
        <p>Frontend is running on: <strong>http://localhost:5173</strong></p>
        <p>Backend API: <strong>http://localhost:5000</strong></p>
        <p>Database Admin: <strong>http://localhost:5050</strong> (admin@vetclinic.com / admin123)</p>
      </div>
    </div>
  )
}

export default App
