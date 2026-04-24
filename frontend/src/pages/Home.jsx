import { Link } from 'react-router-dom'
import { ArrowRight, Heart, Users, Calendar, FileText } from 'lucide-react'
import './Home.css'

function Home({ isAuthenticated, user }) {
  return (
    <div className="home">
      {/* Hero Section */}
      <section className="hero">
        <div className="hero-content">
          <h1 className="hero-title">Welcome to VetClinic</h1>
          <p className="hero-subtitle">
            Your complete veterinary clinic management system
          </p>
          <p className="hero-description">
            Manage appointments, medical records, pets, and more all in one place
          </p>
          
          {!isAuthenticated ? (
            <div className="hero-buttons">
              <Link to="/login" className="btn btn-primary">
                Get Started
                <ArrowRight size={20} />
              </Link>
              <Link to="/register" className="btn btn-secondary">
                Create Account
              </Link>
            </div>
          ) : (
            <div className="hero-welcome">
              <h2>Welcome back, {user?.name || 'User'}! 👋</h2>
              <p>You're all set to manage your clinic</p>
              <Link to="/dashboard" className="btn btn-primary">
                Go to Dashboard
                <ArrowRight size={20} />
              </Link>
            </div>
          )}
        </div>
        
        <div className="hero-image">
          <div className="hero-placeholder">
            <span className="text-6xl">🐾</span>
          </div>
        </div>
      </section>

      {/* Features Section */}
      <section className="features">
        <h2>Powerful Features</h2>
        <div className="features-grid">
          <div className="feature-card">
            <Heart className="feature-icon" />
            <h3>Pet Health Records</h3>
            <p>Complete medical history and health tracking for all pets</p>
          </div>
          <div className="feature-card">
            <Calendar className="feature-icon" />
            <h3>Appointment Management</h3>
            <p>Easy scheduling and tracking of veterinary appointments</p>
          </div>
          <div className="feature-card">
            <Users className="feature-icon" />
            <h3>Client Management</h3>
            <p>Organize and manage all your client and pet information</p>
          </div>
          <div className="feature-card">
            <FileText className="feature-icon" />
            <h3>Medical Records</h3>
            <p>Detailed medical documentation and prescription tracking</p>
          </div>
        </div>
      </section>

      {/* CTA Section */}
      <section className="cta">
        <div className="cta-content">
          <h2>Ready to Transform Your Clinic?</h2>
          <p>Join thousands of veterinary clinics using VetClinic</p>
          {!isAuthenticated ? (
            <Link to="/register" className="btn btn-large">
              Start Free Trial Today
              <ArrowRight size={20} />
            </Link>
          ) : (
            <p className="already-member">You're already a member! Start managing your clinic.</p>
          )}
        </div>
      </section>

      {/* Footer */}
      <footer className="footer">
        <p>&copy; 2026 VetClinic Management System. All rights reserved.</p>
      </footer>
    </div>
  )
}

export default Home
