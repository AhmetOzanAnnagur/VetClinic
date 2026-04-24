import { Link, useNavigate } from 'react-router-dom'
import { Menu, X, LogOut, Home } from 'lucide-react'
import { useState } from 'react'
import './Navigation.css'

function Navigation({ isAuthenticated, user, onLogout }) {
  const [menuOpen, setMenuOpen] = useState(false)
  const navigate = useNavigate()

  const handleLogout = () => {
    onLogout()
    setMenuOpen(false)
    navigate('/')
  }

  return (
    <nav className="navbar">
      <div className="nav-container">
        <Link to="/" className="nav-logo">
          <span className="logo-icon">🐾</span>
          VetClinic
        </Link>

        <div className={`nav-menu ${menuOpen ? 'active' : ''}`}>
          <Link to="/" className="nav-item" onClick={() => setMenuOpen(false)}>
            <Home size={20} />
            Home
          </Link>

          {!isAuthenticated ? (
            <>
              <Link to="/login" className="nav-item" onClick={() => setMenuOpen(false)}>
                Sign In
              </Link>
              <Link to="/register" className="nav-item nav-register" onClick={() => setMenuOpen(false)}>
                Sign Up
              </Link>
            </>
          ) : (
            <>
              <span className="nav-user">Welcome, {user?.name || 'User'}</span>
              <button className="nav-item nav-logout" onClick={handleLogout}>
                <LogOut size={20} />
                Logout
              </button>
            </>
          )}
        </div>

        <div className="nav-toggle" onClick={() => setMenuOpen(!menuOpen)}>
          {menuOpen ? <X size={24} /> : <Menu size={24} />}
        </div>
      </div>
    </nav>
  )
}

export default Navigation
