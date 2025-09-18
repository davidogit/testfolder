// Smooth scrolling for navigation links
document.addEventListener("DOMContentLoaded", () => {
  const darkModeToggle = document.getElementById("darkModeToggle")
  const darkModeIcon = document.getElementById("darkModeIcon")
  const body = document.body

  // Check for saved theme preference or default to light mode
  const currentTheme = localStorage.getItem("theme") || "light"
  body.setAttribute("data-theme", currentTheme)

  // Update icon based on current theme
  updateDarkModeIcon(currentTheme)

  // Dark mode toggle functionality
  darkModeToggle.addEventListener("click", () => {
    const currentTheme = body.getAttribute("data-theme")
    const newTheme = currentTheme === "dark" ? "light" : "dark"

    body.setAttribute("data-theme", newTheme)
    localStorage.setItem("theme", newTheme)
    updateDarkModeIcon(newTheme)
  })

  function updateDarkModeIcon(theme) {
    if (theme === "dark") {
      darkModeIcon.className = "fas fa-sun"
      darkModeToggle.title = "Switch to Light Mode"
    } else {
      darkModeIcon.className = "fas fa-moon"
      darkModeToggle.title = "Switch to Dark Mode"
    }
  }

  // Smooth scroll for navigation links
  const navLinks = document.querySelectorAll('a[href^="#"]')
  navLinks.forEach((link) => {
    link.addEventListener("click", function (e) {
      e.preventDefault()
      const targetId = this.getAttribute("href")
      const targetSection = document.querySelector(targetId)

      if (targetSection) {
        const navbarHeight = document.querySelector(".navbar").offsetHeight
        const targetPosition = targetSection.offsetTop - navbarHeight - 20

        window.scrollTo({
          top: targetPosition,
          behavior: "smooth",
        })
      }
    })
  })

  // Scroll animations
  const observerOptions = {
    threshold: 0.1,
    rootMargin: "0px 0px -50px 0px",
  }

  const observer = new IntersectionObserver((entries) => {
    entries.forEach((entry) => {
      if (entry.isIntersecting) {
        entry.target.classList.add("visible")
      }
    })
  }, observerOptions)

  // Observe all scroll-fade elements
  const scrollElements = document.querySelectorAll(".scroll-fade")
  scrollElements.forEach((el) => observer.observe(el))

  // Navbar background on scroll
  window.addEventListener("scroll", () => {
    const navbar = document.querySelector(".navbar")
    if (window.scrollY > 50) {
      navbar.classList.add("scrolled")
    } else {
      navbar.classList.remove("scrolled")
    }
  })

  // Active navigation highlighting
  const sections = document.querySelectorAll("section[id]")
  const navItems = document.querySelectorAll(".nav-link")

  window.addEventListener("scroll", () => {
    let current = ""
    const scrollPosition = window.scrollY + 100

    sections.forEach((section) => {
      const sectionTop = section.offsetTop
      const sectionHeight = section.clientHeight

      if (scrollPosition >= sectionTop && scrollPosition < sectionTop + sectionHeight) {
        current = section.getAttribute("id")
      }
    })

    navItems.forEach((item) => {
      item.classList.remove("active")
      if (item.getAttribute("href") === `#${current}`) {
        item.classList.add("active")
      }
    })
  })

  // Contact form handling
  const contactForm = document.querySelector(".contact-form")
  if (contactForm) {
    contactForm.addEventListener("submit", function (e) {
      e.preventDefault()

      // Get form data
      const formData = new FormData(this)
      const name = formData.get("name") || document.getElementById("name").value
      const email = formData.get("email") || document.getElementById("email").value
      const message = formData.get("message") || document.getElementById("message").value

      // Basic validation
      if (!name || !email || !message) {
        alert("Please fill in all fields.")
        return
      }

      // Email validation
      const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/
      if (!emailRegex.test(email)) {
        alert("Please enter a valid email address.")
        return
      }

      // Show success message (replace with actual form submission)
      alert("Thank you for your message! We'll get back to you soon.")
      this.reset()

      // Here you would typically send the data to your Django backend
      // Example:
      // fetch('/contact/', {
      //     method: 'POST',
      //     headers: {
      //         'Content-Type': 'application/json',
      //         'X-CSRFToken': getCookie('csrftoken')
      //     },
      //     body: JSON.stringify({
      //         name: name,
      //         email: email,
      //         message: message
      //     })
      // });
    })
  }

  // Pricing card hover effects
  const pricingCards = document.querySelectorAll(".pricing-card")
  pricingCards.forEach((card) => {
    card.addEventListener("mouseenter", function () {
      this.style.transform = "translateY(-15px) scale(1.02)"
    })

    card.addEventListener("mouseleave", function () {
      if (!this.classList.contains("popular")) {
        this.style.transform = "translateY(0) scale(1)"
      } else {
        this.style.transform = "translateY(0) scale(1.05)"
      }
    })
  })

  // Feature card animations
  const featureCards = document.querySelectorAll(".feature-card")
  featureCards.forEach((card, index) => {
    card.style.animationDelay = `${index * 0.1}s`
  })

  // Mobile menu close on link click
  const mobileNavLinks = document.querySelectorAll(".navbar-nav .nav-link")
  const navbarCollapse = document.querySelector(".navbar-collapse")

  mobileNavLinks.forEach((link) => {
    link.addEventListener("click", () => {
      if (navbarCollapse.classList.contains("show")) {
        const bsCollapse = window.bootstrap.Collapse(navbarCollapse)
        bsCollapse.hide()
      }
    })
  })

  // Parallax effect for hero section
  window.addEventListener("scroll", () => {
    const scrolled = window.pageYOffset
    const heroSection = document.querySelector(".hero-section")
    const heroImage = document.querySelector(".hero-image")

    if (heroSection && heroImage) {
      const rate = scrolled * -0.5
      heroImage.style.transform = `translateY(${rate}px)`
    }
  })

  // Counter animation for statistics (if you add them later)
  function animateCounter(element, target, duration = 2000) {
    let start = 0
    const increment = target / (duration / 16)

    const timer = setInterval(() => {
      start += increment
      element.textContent = Math.floor(start)

      if (start >= target) {
        element.textContent = target
        clearInterval(timer)
      }
    }, 16)
  }

  // Initialize tooltips if Bootstrap tooltips are used
  const tooltipTriggerList = [].slice.call(document.querySelectorAll('[data-bs-toggle="tooltip"]'))
  const tooltipList = tooltipTriggerList.map((tooltipTriggerEl) => new window.bootstrap.Tooltip(tooltipTriggerEl))

  // Add loading animation
  window.addEventListener("load", () => {
    document.body.classList.add("loaded")
  })
})

// Utility function to get CSRF token for Django
function getCookie(name) {
  let cookieValue = null
  if (document.cookie && document.cookie !== "") {
    const cookies = document.cookie.split(";")
    for (let i = 0; i < cookies.length; i++) {
      const cookie = cookies[i].trim()
      if (cookie.substring(0, name.length + 1) === name + "=") {
        cookieValue = decodeURIComponent(cookie.substring(name.length + 1))
        break
      }
    }
  }
  return cookieValue
}

// Smooth reveal animations
function revealOnScroll() {
  const reveals = document.querySelectorAll(".scroll-fade")

  reveals.forEach((element) => {
    const windowHeight = window.innerHeight
    const elementTop = element.getBoundingClientRect().top
    const elementVisible = 150

    if (elementTop < windowHeight - elementVisible) {
      element.classList.add("visible")
    }
  })
}

// Throttle scroll events for better performance
let ticking = false

function updateOnScroll() {
  revealOnScroll()
  ticking = false
}

window.addEventListener("scroll", () => {
  if (!ticking) {
    requestAnimationFrame(updateOnScroll)
    ticking = true
  }
})
