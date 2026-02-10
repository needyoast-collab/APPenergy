import { useState, useEffect } from 'react'
import axios from 'axios'
import './App.css'

function App() {
  const [projects, setProjects] = useState([])

  const fetchProjects = () => {
    axios.get('http://127.0.0.1:8000/api/projects/')
      .then(response => setProjects(response.data))
      .catch(error => console.error(error))
  }

  useEffect(() => {
    fetchProjects()
  }, [])

  const handleAddItem = (e, projectId) => {
    e.preventDefault()
    const formData = new FormData(e.target)
    
    const newItem = {
      project: projectId,
      item_type: formData.get('item_type'),
      name: formData.get('name'),
      quantity: Number(formData.get('quantity')),
      price: Number(formData.get('price')),
      unit: 'шт'
    }

    axios.post('http://127.0.0.1:8000/api/estimates/', newItem)
      .then(() => {
        e.target.reset()
        fetchProjects()
      })
      .catch(err => alert("Ошибка!"))
  }

  const handleDeleteItem = (itemId) => {
    if(!confirm("Удалить?")) return
    axios.delete(`http://127.0.0.1:8000/api/estimates/${itemId}/`)
      .then(fetchProjects)
  }

  return (
    <div style={{ padding: '40px', maxWidth: '1000px', margin: '0 auto', fontFamily: 'Arial, sans-serif' }}>
      <h1 style={{ textAlign: 'center', marginBottom: '30px', color: '#fff' }}>🏗 Gectaro Dark</h1>
      
      <div style={{ display: 'grid', gap: '40px' }}>
        {projects.map(project => {
          
          // --- ЗАМЕНИ ЭТОТ БЛОК ---
          
          // Добавляем защиту ( || [] ), чтобы не падало, если смета пустая
          const items = project.estimate_items || []; 

          const materialsCost = items
            .filter(item => item.item_type === 'material')
            .reduce((sum, item) => sum + (item.price * item.quantity), 0)

          const worksCost = items
            .filter(item => item.item_type === 'work')
            .reduce((sum, item) => sum + (item.price * item.quantity), 0)

          // ------------------------
          const totalCost = materialsCost + worksCost
          const profit = Number(project.budget) - totalCost

          return (
            <div key={project.id} style={{ 
              border: '1px solid #444', 
              borderRadius: '16px', 
              background: '#1a1a1a', /* 🌑 Темный фон карточки */
              color: '#eee',         /* 🌑 Светлый текст */
              boxShadow: '0 10px 20px rgba(0,0,0,0.5)', 
              overflow: 'hidden' 
            }}>
              
              {/* Шапка проекта */}
              <div style={{ padding: '25px', background: '#252525', borderBottom: '1px solid #444', display: 'flex', justifyContent: 'space-between' }}>
                <div>
                  <div style={{ display: 'flex', alignItems: 'center', gap: '15px' }}>
                    <h2 style={{ margin: 0, color: '#fff' }}>{project.name}</h2>
                    
                    {/* 📄 КНОПКА PDF */}
                    <a 
                      href={`http://127.0.0.1:8000/api/projects/${project.id}/pdf/`} 
                      target="_blank"
                      style={{ 
                        textDecoration: 'none', 
                        background: '#444', 
                        color: 'white', 
                        padding: '5px 10px', 
                        borderRadius: '5px', 
                        fontSize: '12px',
                        border: '1px solid #666'
                      }}
                    >
                      📄 PDF
                    </a>

                    {/* 📊 КНОПКА EXCEL (НОВАЯ) */}
                    <a 
                      href={`http://127.0.0.1:8000/api/projects/${project.id}/excel/`} 
                      target="_blank"
                      style={{ 
                        textDecoration: 'none', 
                        background: '#27ae60', /* Зеленый цвет Excel */
                        color: 'white', 
                        padding: '5px 10px', 
                        borderRadius: '5px', 
                        fontSize: '12px',
                        border: '1px solid #2ecc71'
                      }}
                    >
                      📊 XLSX
                    </a>
                  </div>
                  

                  <p style={{ margin: '5px 0 0 0', color: '#aaa' }}>📍 {project.address}</p>
                </div>
                
                <div style={{ textAlign: 'right', fontSize: '14px' }}>
                  {/* ... тут код денег, который был ... */}
                  <div style={{ color: '#ccc' }}>Бюджет: <b>{Number(project.budget).toLocaleString()} ₽</b></div>
                  <div style={{ marginTop: '5px', color: '#e67e22' }}>🧱 Материалы: <b>{materialsCost.toLocaleString()} ₽</b></div>
                  <div style={{ color: '#3498db' }}>🔨 Работы: <b>{worksCost.toLocaleString()} ₽</b></div>
                  <div style={{ fontSize: '18px', marginTop: '10px', color: profit >= 0 ? '#2ecc71' : '#e74c3c' }}>
                    Итого: <b>{profit.toLocaleString()} ₽</b>
                  </div>
                </div>
              </div>

              <div style={{ padding: '25px' }}>
                <table style={{ width: '100%', borderCollapse: 'collapse', marginBottom: '25px', color: '#ddd' }}>
                  <thead style={{ background: '#333' }}>
                    <tr>
                      <th style={{ padding: '10px' }}>Тип</th>
                      <th style={{ padding: '10px', textAlign: 'left' }}>Наименование</th>
                      <th style={{ padding: '10px' }}>Кол-во</th>
                      <th style={{ padding: '10px' }}>Цена</th>
                      <th style={{ padding: '10px' }}>Сумма</th>
                      <th></th>
                    </tr>
                  </thead>
                  <tbody>
                    {project.estimate_items.map(item => (
                      <tr key={item.id} style={{ borderBottom: '1px solid #444' }}>
                        <td style={{ padding: '10px', textAlign: 'center', fontSize: '20px' }}>
                          {item.item_type === 'material' ? '🧱' : '🔨'}
                        </td>
                        <td style={{ padding: '10px' }}>{item.name}</td>
                        <td style={{ padding: '10px', textAlign: 'center' }}>{item.quantity}</td>
                        <td style={{ padding: '10px', textAlign: 'center' }}>{Number(item.price).toLocaleString()}</td>
                        <td style={{ padding: '10px', textAlign: 'center', fontWeight: 'bold', color: '#fff' }}>
                          {(item.quantity * item.price).toLocaleString()}
                        </td>
                        <td style={{ padding: '10px', textAlign: 'center' }}>
                          <button onClick={() => handleDeleteItem(item.id)} style={{ color: '#ff6b6b', border: 'none', background: 'none', cursor: 'pointer', fontSize: '16px' }}>✖</button>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>

                {/* ФОРМА (Темная) */}
                <form onSubmit={(e) => handleAddItem(e, project.id)} style={{ display: 'grid', gridTemplateColumns: 'auto 3fr 1fr 1fr auto', gap: '10px', background: '#252525', padding: '15px', borderRadius: '8px', border: '1px solid #444' }}>
                  
                  <select name="item_type" style={{ padding: '10px', borderRadius: '6px', background: '#333', color: 'white', border: '1px solid #555' }}>
                    <option value="work">🔨 Работа</option>
                    <option value="material">🧱 Материал</option>
                  </select>

                  <input name="name" placeholder="Название..." required style={{ padding: '10px', borderRadius: '6px', background: '#333', color: 'white', border: '1px solid #555' }} />
                  <input name="quantity" type="number" placeholder="К-во" required style={{ padding: '10px', borderRadius: '6px', background: '#333', color: 'white', border: '1px solid #555' }} />
                  <input name="price" type="number" placeholder="Цена" required style={{ padding: '10px', borderRadius: '6px', background: '#333', color: 'white', border: '1px solid #555' }} />
                  <button type="submit" style={{ padding: '10px 20px', background: '#2980b9', color: 'white', border: 'none', borderRadius: '6px', cursor: 'pointer' }}>
                    +
                  </button>
                </form>

              </div>
            </div>
          )
        })}
      </div>
    </div>
  )
}

export default App