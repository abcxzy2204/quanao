// Admin Panel JavaScript

// Validation functions
function validateUsername() {
    const username = document.getElementById('newUsername').value;
    const errorElement = document.getElementById('usernameError');
    const pattern = /^[a-zA-Z0-9_]{3,20}$/;
    
    if (username.length === 0) {
        errorElement.textContent = 'Tên đăng nhập không được để trống';
        return false;
    } else if (!pattern.test(username)) {
        errorElement.textContent = 'Tên đăng nhập phải từ 3-20 ký tự, chỉ chứa chữ cái, số và dấu gạch dưới';
        return false;
    } else {
        errorElement.textContent = '';
        return true;
    }
}

function validateEmail() {
    const email = document.getElementById('newEmail').value;
    const errorElement = document.getElementById('emailError');
    const pattern = /^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/;
    
    if (email.length === 0) {
        errorElement.textContent = 'Email không được để trống';
        return false;
    } else if (!pattern.test(email)) {
        errorElement.textContent = 'Vui lòng nhập email hợp lệ';
        return false;
    } else {
        errorElement.textContent = '';
        return true;
    }
}

function validatePassword() {
    const password = document.getElementById('newPassword').value;
    const errorElement = document.getElementById('passwordError');
    const strengthElement = document.getElementById('passwordStrength');
    
    if (password.length === 0) {
        errorElement.textContent = 'Mật khẩu không được để trống';
        strengthElement.innerHTML = '';
        return false;
    }
    
    // Password strength check
    let strength = 0;
    let feedback = [];
    
    if (password.length >= 8) strength++;
    else feedback.push('Ít nhất 8 ký tự');
    
    if (/[a-z]/.test(password)) strength++;
    else feedback.push('Chữ thường');
    
    if (/[A-Z]/.test(password)) strength++;
    else feedback.push('Chữ hoa');
    
    if (/\d/.test(password)) strength++;
    else feedback.push('Số');
    
    if (/[@$!%*?&]/.test(password)) strength++;
    else feedback.push('Ký tự đặc biệt');
    
    let strengthText = '';
    let strengthClass = '';
    
    switch(strength) {
        case 0:
        case 1:
            strengthText = 'Rất yếu';
            strengthClass = 'very-weak';
            break;
        case 2:
            strengthText = 'Yếu';
            strengthClass = 'weak';
            break;
        case 3:
            strengthText = 'Trung bình';
            strengthClass = 'medium';
            break;
        case 4:
            strengthText = 'Mạnh';
            strengthClass = 'strong';
            break;
        case 5:
            strengthText = 'Rất mạnh';
            strengthClass = 'very-strong';
            break;
    }
    
    strengthElement.innerHTML = `<span class="strength-${strengthClass}">${strengthText}</span>`;
    
    if (strength < 3) {
        errorElement.textContent = 'Mật khẩu quá yếu. Cần: ' + feedback.join(', ');
        return false;
    } else {
        errorElement.textContent = '';
        return true;
    }
}

function validateConfirmPassword() {
    const password = document.getElementById('newPassword').value;
    const confirmPassword = document.getElementById('confirmPassword').value;
    const errorElement = document.getElementById('confirmPasswordError');
    
    if (confirmPassword.length === 0) {
        errorElement.textContent = 'Vui lòng xác nhận mật khẩu';
        return false;
    } else if (password !== confirmPassword) {
        errorElement.textContent = 'Mật khẩu xác nhận không khớp';
        return false;
    } else {
        errorElement.textContent = '';
        return true;
    }
}

function togglePassword() {
    const passwordInput = document.getElementById('newPassword');
    const toggleBtn = passwordInput.nextElementSibling;
    const icon = toggleBtn.querySelector('i');
    
    if (passwordInput.type === 'password') {
        passwordInput.type = 'text';
        icon.className = 'fas fa-eye-slash';
    } else {
        passwordInput.type = 'password';
        icon.className = 'fas fa-eye';
    }
}

function toggleConfirmPassword() {
    const passwordInput = document.getElementById('confirmPassword');
    const toggleBtn = passwordInput.nextElementSibling;
    const icon = toggleBtn.querySelector('i');
    
    if (passwordInput.type === 'password') {
        passwordInput.type = 'text';
        icon.className = 'fas fa-eye-slash';
    } else {
        passwordInput.type = 'password';
        icon.className = 'fas fa-eye';
    }
}

function validateForm() {
    const isUsernameValid = validateUsername();
    const isEmailValid = validateEmail();
    const isPasswordValid = validatePassword();
    const isConfirmPasswordValid = validateConfirmPassword();
    
    if (!isUsernameValid || !isEmailValid || !isPasswordValid || !isConfirmPasswordValid) {
        alert('Vui lòng kiểm tra lại thông tin nhập vào!');
        return false;
    }
    
    return confirm('Bạn có chắc chắn muốn thêm tài khoản này không?');
}

// Show loading state on form submit
function showLoadingState() {
    const submitBtn = document.getElementById('submitBtn');
    if (submitBtn) {
        submitBtn.classList.add('loading');
        submitBtn.disabled = true;
        submitBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Đang xử lý...';
    }
}

// Hide loading state
function hideLoadingState() {
    const submitBtn = document.getElementById('submitBtn');
    if (submitBtn) {
        submitBtn.classList.remove('loading');
        submitBtn.disabled = false;
        submitBtn.innerHTML = '<i class="fas fa-plus-circle"></i> Thêm Tài khoản';
    }
}

// Auto-hide messages after 5 seconds
function autoHideMessages() {
    const messages = document.querySelectorAll('.message');
    messages.forEach(message => {
        setTimeout(() => {
            message.style.opacity = '0';
            setTimeout(() => {
                message.style.display = 'none';
            }, 300);
        }, 5000);
    });
}

// Initialize admin panel functionality
document.addEventListener('DOMContentLoaded', function() {
    // Real-time validation for form inputs
    const usernameInput = document.getElementById('newUsername');
    const emailInput = document.getElementById('newEmail');
    const passwordInput = document.getElementById('newPassword');
    const confirmPasswordInput = document.getElementById('confirmPassword');
    
    if (usernameInput) {
        usernameInput.addEventListener('input', validateUsername);
    }
    if (emailInput) {
        emailInput.addEventListener('input', validateEmail);
    }
    if (passwordInput) {
        passwordInput.addEventListener('input', validatePassword);
    }
    if (confirmPasswordInput) {
        confirmPasswordInput.addEventListener('input', validateConfirmPassword);
    }
    
    // Auto-hide messages
    autoHideMessages();
    
    // Add loading state to forms
    const forms = document.querySelectorAll('form');
    forms.forEach(form => {
        form.addEventListener('submit', function() {
            if (this.id === 'addAccountForm') {
                if (validateForm()) {
                    showLoadingState();
                } else {
                    return false;
                }
            }
        });
    });
    
    // Confirm delete actions
    const deleteButtons = document.querySelectorAll('.delete-btn');
    deleteButtons.forEach(button => {
        button.addEventListener('click', function(e) {
            const username = this.closest('tr').querySelector('td:nth-child(2)').textContent;
            if (!confirm(`Bạn có chắc chắn muốn xóa tài khoản "${username}" này không?`)) {
                e.preventDefault();
            }
        });
    });
    
    // Add smooth scrolling for anchor links
    const anchorLinks = document.querySelectorAll('a[href^="#"]');
    anchorLinks.forEach(link => {
        link.addEventListener('click', function(e) {
            e.preventDefault();
            const target = document.querySelector(this.getAttribute('href'));
            if (target) {
                target.scrollIntoView({
                    behavior: 'smooth',
                    block: 'start'
                });
            }
        });
    });
});

// Export functions for global access
window.adminUtils = {
    validateUsername,
    validateEmail,
    validatePassword,
    validateConfirmPassword,
    togglePassword,
    toggleConfirmPassword,
    validateForm,
    showLoadingState,
    hideLoadingState
};

// Admin Dashboard JavaScript
document.addEventListener('DOMContentLoaded', function() {
    // Initialize dashboard
    initializeDashboard();
    
    // Auto refresh every 30 seconds
    setInterval(function() {
        refreshDashboard();
    }, 30000);
    
    // Add event listeners
    addEventListeners();
});

function initializeDashboard() {
    // Animate stat cards on load
    animateStatCards();
    
    // Add loading indicators
    addLoadingIndicators();
    
    // Initialize tooltips
    initializeTooltips();
}

function animateStatCards() {
    const statCards = document.querySelectorAll('.stat-card');
    statCards.forEach((card, index) => {
        setTimeout(() => {
            card.style.opacity = '0';
            card.style.transform = 'translateY(20px)';
            card.style.transition = 'all 0.5s ease';
            
            setTimeout(() => {
                card.style.opacity = '1';
                card.style.transform = 'translateY(0)';
            }, 100);
        }, index * 100);
    });
}

function addLoadingIndicators() {
    // Add loading spinner to activity sections
    const activitySections = document.querySelectorAll('.activity-section');
    activitySections.forEach(section => {
        const loadingDiv = document.createElement('div');
        loadingDiv.className = 'loading-indicator';
        loadingDiv.innerHTML = '<div class="loading"></div> <span>Đang tải...</span>';
        loadingDiv.style.display = 'none';
        section.appendChild(loadingDiv);
    });
}

function initializeTooltips() {
    // Add tooltips to stat cards
    const statCards = document.querySelectorAll('.stat-card');
    statCards.forEach(card => {
        const label = card.querySelector('.label').textContent;
        card.title = `Xem chi tiết ${label.toLowerCase()}`;
    });
}

function addEventListeners() {
    // Add click events to stat cards
    const statCards = document.querySelectorAll('.stat-card');
    statCards.forEach(card => {
        card.addEventListener('click', function() {
            const label = this.querySelector('.label').textContent;
            navigateToSection(label);
        });
    });
    
    // Add hover effects to activity items
    const activityItems = document.querySelectorAll('.recent-activities ul li');
    activityItems.forEach(item => {
        item.addEventListener('mouseenter', function() {
            this.style.transform = 'translateX(5px)';
        });
        
        item.addEventListener('mouseleave', function() {
            this.style.transform = 'translateX(0)';
        });
    });
}

function navigateToSection(sectionName) {
    // Navigate to appropriate section based on stat card clicked
    const sectionMap = {
        'Tổng Tài khoản': '/AccountManagementServlet',
        'Tổng Sản phẩm': '/ProductManagementServlet',
        'Đơn hàng mới': '/OrderManagementServlet',
        'Doanh thu Tháng này': '/ReportServlet',
        'Tổng Doanh thu': '/ReportServlet'
    };
    
    if (sectionMap[sectionName]) {
        window.location.href = getContextPath() + sectionMap[sectionName];
    }
}

function refreshDashboard() {
    // Show loading indicator
    showLoadingIndicator();
    
    // Reload the page
    setTimeout(() => {
        window.location.reload();
    }, 1000);
}

function showLoadingIndicator() {
    const loadingOverlay = document.createElement('div');
    loadingOverlay.className = 'loading-overlay';
    loadingOverlay.innerHTML = `
        <div class="loading-content">
            <div class="loading"></div>
            <p>Đang cập nhật dữ liệu...</p>
        </div>
    `;
    
    // Add styles
    loadingOverlay.style.cssText = `
        position: fixed;
        top: 0;
        left: 0;
        width: 100%;
        height: 100%;
        background: rgba(0,0,0,0.5);
        display: flex;
        justify-content: center;
        align-items: center;
        z-index: 9999;
    `;
    
    const loadingContent = loadingOverlay.querySelector('.loading-content');
    loadingContent.style.cssText = `
        background: white;
        padding: 2rem;
        border-radius: 10px;
        text-align: center;
        box-shadow: 0 5px 20px rgba(0,0,0,0.3);
    `;
    
    document.body.appendChild(loadingOverlay);
}

function getContextPath() {
    // Get the context path from the current URL
    const path = window.location.pathname;
    const contextPath = path.substring(0, path.indexOf('/admin'));
    return contextPath || '';
}

// Utility functions
function formatNumber(num) {
    return new Intl.NumberFormat('vi-VN').format(num);
}

function formatCurrency(amount) {
    return new Intl.NumberFormat('vi-VN', {
        style: 'currency',
        currency: 'VND'
    }).format(amount);
}

function formatDate(date) {
    return new Intl.DateTimeFormat('vi-VN', {
        year: 'numeric',
        month: '2-digit',
        day: '2-digit',
        hour: '2-digit',
        minute: '2-digit'
    }).format(new Date(date));
}

// Export functions for use in other scripts
window.AdminDashboard = {
    refreshDashboard,
    formatNumber,
    formatCurrency,
    formatDate
}; 