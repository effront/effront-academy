import { describe, it, expect, beforeEach } from 'vitest'
import { useGuidedTour, type GuidedTourStep } from '../app/composables/useGuidedTour'

const STEPS: GuidedTourStep[] = [
  { title: 'Passo 1', body: 'Bem-vindo a aula' },
  { target: '#conteudo', title: 'Passo 2', body: 'Aqui fica o conteúdo', placement: 'bottom' },
  { title: 'Passo 3', body: 'Conclua quando quiser' }
]

describe('useGuidedTour', () => {
  beforeEach(() => {
    localStorage.clear()
  })

  it('avanca e volta entre os passos', () => {
    const tour = useGuidedTour('aula-abc', STEPS)
    tour.start()

    expect(tour.active.value).toBe(true)
    expect(tour.currentIndex.value).toBe(0)
    expect(tour.total.value).toBe(3)
    expect(tour.isFirst.value).toBe(true)

    tour.next()
    expect(tour.currentIndex.value).toBe(1)
    expect(tour.currentStep.value?.title).toBe('Passo 2')
    expect(tour.isFirst.value).toBe(false)
    expect(tour.isLast.value).toBe(false)

    tour.prev()
    expect(tour.currentIndex.value).toBe(0)

    tour.prev()
    expect(tour.currentIndex.value).toBe(0)
  })

  it('concluir no ultimo passo fecha o tour e persiste', () => {
    const tour = useGuidedTour('aula-fim', STEPS)
    tour.start()
    tour.next()
    tour.next()
    expect(tour.isLast.value).toBe(true)

    tour.next()
    expect(tour.active.value).toBe(false)
    expect(tour.completed.value).toBe(true)
    expect(tour.isDone()).toBe(true)
    expect(localStorage.getItem('effront-tour-aula-fim')).toBe('done')
  })

  it('pular fecha e persiste a conclusao', () => {
    const tour = useGuidedTour('aula-skip', STEPS)
    tour.start()
    tour.skip()

    expect(tour.active.value).toBe(false)
    expect(tour.isDone()).toBe(true)
    expect(localStorage.getItem('effront-tour-aula-skip')).toBe('done')
  })

  it('nao reabre se ja foi concluido', () => {
    localStorage.setItem('effront-tour-aula-done', 'done')
    const tour = useGuidedTour('aula-done', STEPS)
    tour.start()
    expect(tour.active.value).toBe(false)
  })

  it('nao inicia sem passos', () => {
    const tour = useGuidedTour('aula-vazia', [])
    tour.start()
    expect(tour.active.value).toBe(false)
  })
})
