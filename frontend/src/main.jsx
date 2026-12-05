import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'
import './index.css'
import './design.css'
import '@fontsource-variable/space-grotesk/index.css'
import '@fontsource-variable/manrope/index.css'
import './brand.css'
import './workspace-dark.css'
import App from './App.jsx'

createRoot(document.getElementById('root')).render(
  <StrictMode>
    <App />
  </StrictMode>,
)


